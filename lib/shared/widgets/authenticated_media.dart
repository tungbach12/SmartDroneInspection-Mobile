import 'dart:collection';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/env/app_environment.dart';
import 'package:smart_drone_inspection/core/network/providers.dart';
import 'package:smart_drone_inspection/core/theme/app_theme.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';

/// Bounded in-memory LRU cache + single-flight loader for authenticated MinIO/API image bytes.
class _AuthenticatedMediaCache {
  static const int _maxEntries = 100;
  final LinkedHashMap<String, Uint8List> _bytes =
      LinkedHashMap<String, Uint8List>();
  final Map<String, Future<Uint8List?>> _inFlight =
      <String, Future<Uint8List?>>{};

  Uint8List? peek(String path) {
    final hit = _bytes.remove(path);
    if (hit != null) {
      _bytes[path] = hit;
    }
    return hit;
  }

  Future<Uint8List?> fetch(Dio dio, String path) {
    final cached = peek(path);
    if (cached != null) return Future<Uint8List?>.value(cached);
    final pending = _inFlight[path];
    if (pending != null) return pending;

    final future = () async {
      try {
        final response = await dio.get<List<int>>(
          path,
          options: Options(responseType: ResponseType.bytes),
        );
        final raw = response.data;
        if (raw == null || raw.isEmpty) return null;
        final data = Uint8List.fromList(raw);
        if (_bytes.length >= _maxEntries) {
          _bytes.remove(_bytes.keys.first);
        }
        _bytes[path] = data;
        return data;
      } catch (_) {
        return null;
      } finally {
        _inFlight.remove(path);
      }
    }();
    _inFlight[path] = future;
    return future;
  }
}

final _mediaCacheProvider = Provider<_AuthenticatedMediaCache>(
  (ref) => _AuthenticatedMediaCache(),
);

final authenticatedMediaBytesProvider =
    FutureProvider.family<Uint8List?, String>((ref, path) async {
      final cache = ref.read(_mediaCacheProvider);
      final cached = cache.peek(path);
      if (cached != null) return cached;
      return cache.fetch(ref.read(dioProvider), path);
    });

/// Renders an image fetched from an authenticated backend endpoint via Bearer JWT,
/// gracefully showing [fallback] while loading or when unavailable.
class AuthenticatedBytesImage extends ConsumerWidget {
  const AuthenticatedBytesImage({
    super.key,
    required this.path,
    required this.fallback,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.showBorder = true,
  });

  final String path;
  final Widget fallback;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final cache = ref.read(_mediaCacheProvider);
    final cached = cache.peek(path);
    final bytesAsync = cached != null
        ? AsyncValue<Uint8List?>.data(cached)
        : ref.watch(authenticatedMediaBytesProvider(path));
    final bytes = bytesAsync.value;

    final child = bytes != null && bytes.isNotEmpty
        ? ClipRRect(
            borderRadius: borderRadius,
            child: Image.memory(
              bytes,
              width: width,
              height: height,
              fit: fit,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback,
            ),
          )
        : fallback;

    if (!showBorder || bytes == null || bytes.isEmpty) {
      return SizedBox(width: width, height: height, child: child);
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: scheme.outlineVariant),
        color: scheme.surfaceContainerLow,
      ),
      child: child,
    );
  }
}

/// Picks the primary uploaded photo (preferring ASSET_PHOTO) for an asset and
/// renders it as a rounded thumbnail, falling back to a tinted glyph badge.
class AssetPhotoThumbnail extends ConsumerWidget {
  const AssetPhotoThumbnail({
    super.key,
    required this.assetId,
    this.size = 42,
    this.borderRadius = 11,
    this.fallbackIcon = Icons.domain_rounded,
    this.fallbackTone = StatusTone.primary,
  });

  final String assetId;
  final double size;
  final double borderRadius;
  final IconData fallbackIcon;
  final StatusTone fallbackTone;

  static AssetDocument? selectPrimaryImage(List<AssetDocument> docs) {
    final imageDocs = docs.where((d) => d.isImage).toList();
    if (imageDocs.isEmpty) return null;
    for (final doc in imageDocs) {
      if (doc.documentType.toUpperCase() == 'ASSET_PHOTO') return doc;
    }
    return imageDocs.first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = LeadingGlyphBadge(
      icon: fallbackIcon,
      tone: fallbackTone,
      size: size,
    );
    if (assetId.trim().isEmpty) return fallback;

    final docsAsync = ref.watch(assetDocumentsProvider(assetId));
    final docs = docsAsync.value;
    if (docs == null || docs.isEmpty) return fallback;

    final primary = selectPrimaryImage(docs);
    if (primary == null) return fallback;

    return AuthenticatedBytesImage(
      path: '/assets/$assetId/documents/${primary.id}/content',
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(borderRadius),
      fallback: fallback,
    );
  }
}

/// Circular user avatar supporting `data:image/...;base64,...`, authenticated API
/// URLs, and external image URLs with an uppercase initial fallback.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.fullName,
    this.avatarUrl,
    this.size = 54,
  });

  final String fullName;
  final String? avatarUrl;
  final double size;

  static Uint8List? _tryDecodeDataUri(String raw) {
    if (!raw.startsWith('data:image/')) return null;
    try {
      final data = UriData.parse(raw);
      final bytes = data.contentAsBytes();
      return bytes.isEmpty ? null : bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trimmed = avatarUrl?.trim() ?? '';
    final initial = fullName.trim().isNotEmpty
        ? fullName.trim()[0].toUpperCase()
        : 'C';

    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppTheme.brandActionGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: size * 0.37,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );

    if (trimmed.isEmpty) return fallback;

    final dataBytes = _tryDecodeDataUri(trimmed);
    if (dataBytes != null) {
      return _wrapCircle(
        context,
        Image.memory(
          dataBytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallback,
        ),
      );
    }

    final apiBase = AppEnvironment.apiBaseUrl;
    if (trimmed.startsWith('/') || trimmed.startsWith(apiBase)) {
      final path = trimmed.startsWith(apiBase)
          ? trimmed.substring(apiBase.length)
          : trimmed;
      return _wrapCircle(
        context,
        AuthenticatedBytesImage(
          path: path,
          width: size,
          height: size,
          borderRadius: BorderRadius.circular(size),
          showBorder: false,
          fallback: fallback,
        ),
      );
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return _wrapCircle(
        context,
        Image.network(
          trimmed,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        ),
      );
    }

    return fallback;
  }

  Widget _wrapCircle(BuildContext context, Widget child) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(child: child),
    );
  }
}
