import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/network/api_failure.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/features/assets/data/asset_repository.dart';
import 'package:smart_drone_inspection/features/assets/domain/airspace_zones.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';

class AssetListNotifier extends AsyncNotifier<List<Asset>> {
  String _searchQuery = '';
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  String get searchQuery => _searchQuery;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;

  @override
  Future<List<Asset>> build() => _fetch(1);

  Future<List<Asset>> _fetch(int page) async {
    final result = await ref
        .read(assetRepositoryProvider)
        .listPaged(
          page: page,
          pageSize: 20,
          search: _searchQuery.isEmpty ? null : _searchQuery,
        );
    return switch (result) {
      ApiSuccess(:final data) => () {
        _page = data.page;
        _hasMore = data.hasMore;
        return data.items;
      }(),
      ApiError(:final failure) => throw ApiFailureException(failure),
    };
  }

  Future<void> setSearch(String query) async {
    _searchQuery = query.trim();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetch(1));
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetch(1));
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await _fetch(_page + 1);
      final current = state.value ?? const <Asset>[];
      final existing = {for (final a in current) a.id};
      state = AsyncData([
        ...current,
        for (final item in next)
          if (!existing.contains(item.id)) item,
      ]);
    } finally {
      _loadingMore = false;
    }
  }

  Future<ApiResult<Asset>> createAsset(CreateAssetInput input) async {
    final res = await ref.read(assetRepositoryProvider).create(input);
    if (res is ApiSuccess<Asset>) {
      await refresh();
    }
    return res;
  }

  Future<ApiResult<Asset>> updateAsset(
    String id,
    UpdateAssetInput input,
  ) async {
    final res = await ref.read(assetRepositoryProvider).update(id, input);
    if (res is ApiSuccess<Asset>) {
      await refresh();
    }
    return res;
  }

  Future<ApiResult<Asset>> retireAsset(String id) async {
    final res = await ref.read(assetRepositoryProvider).retire(id);
    if (res is ApiSuccess<Asset>) {
      await refresh();
    }
    return res;
  }
}

final assetListProvider = AsyncNotifierProvider<AssetListNotifier, List<Asset>>(
  AssetListNotifier.new,
);

final assetCategoriesProvider = FutureProvider<List<AssetCategory>>((
  ref,
) async {
  final res = await ref.read(assetRepositoryProvider).listCategories();
  return switch (res) {
    ApiSuccess(:final data) => data,
    ApiError(:final failure) => throw ApiFailureException(failure),
  };
});

final assetDetailProvider = FutureProvider.family<Asset, String>((
  ref,
  assetId,
) async {
  final res = await ref.read(assetRepositoryProvider).getById(assetId);
  return switch (res) {
    ApiSuccess(:final data) => data,
    ApiError(:final failure) => throw ApiFailureException(failure),
  };
});

final assetDocumentsProvider =
    FutureProvider.family<List<AssetDocument>, String>((ref, assetId) async {
      final res = await ref
          .read(assetRepositoryProvider)
          .listDocuments(assetId);
      return switch (res) {
        ApiSuccess(:final data) => data,
        ApiError(:final failure) => throw ApiFailureException(failure),
      };
    });

class AirspaceEvalQuery {
  AirspaceEvalQuery({
    this.latitude,
    this.longitude,
    List<GeoPointDto> boundaryPolygon = const <GeoPointDto>[],
  }) : boundaryPolygon = List.unmodifiable(boundaryPolygon),
       _polyKey = boundaryPolygon
           .map(
             (p) =>
                 '${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}',
           )
           .join(';');

  final double? latitude;
  final double? longitude;
  final List<GeoPointDto> boundaryPolygon;
  final String _polyKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AirspaceEvalQuery &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          _polyKey == other._polyKey;

  @override
  int get hashCode => Object.hash(latitude, longitude, _polyKey);
}

final remoteAirspaceEvalProvider =
    FutureProvider.family<AirspaceEvaluationResult?, AirspaceEvalQuery>((
      ref,
      query,
    ) {
      return ref
          .read(assetRepositoryProvider)
          .evaluateAirspaceRemote(
            latitude: query.latitude,
            longitude: query.longitude,
            boundaryPolygon: query.boundaryPolygon,
          );
    });

/// Debounces live coordinate/polygon evaluations in interactive forms/dialogs against `/airspace/evaluate`.
class DebouncedAirspaceEvaluator {
  DebouncedAirspaceEvaluator(this._repository);

  final AssetRepository _repository;
  Timer? _timer;
  String? _cachedKey;
  AirspaceEvaluationResult? _cachedResult;
  String? _scheduledKey;
  bool _disposed = false;

  static String buildKey({
    double? latitude,
    double? longitude,
    List<GeoPointDto> boundaryPolygon = const <GeoPointDto>[],
  }) {
    if (boundaryPolygon.length >= 3) {
      final pts = boundaryPolygon
          .map(
            (p) =>
                '${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}',
          )
          .join(';');
      return 'poly:$pts';
    }
    if (latitude != null && longitude != null) {
      return 'pt:${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';
    }
    return '';
  }

  AirspaceEvaluationResult? resolveOrSchedule({
    double? latitude,
    double? longitude,
    List<GeoPointDto> boundaryPolygon = const <GeoPointDto>[],
    AirspaceEvaluationResult? fallback,
    required void Function() onUpdated,
  }) {
    final key = buildKey(
      latitude: latitude,
      longitude: longitude,
      boundaryPolygon: boundaryPolygon,
    );
    if (key.isEmpty) {
      _timer?.cancel();
      _scheduledKey = null;
      return fallback;
    }
    if (_cachedKey == key && _cachedResult != null) {
      return _cachedResult;
    }
    if (_scheduledKey != key) {
      _timer?.cancel();
      _scheduledKey = key;
      final polySnapshot = List<GeoPointDto>.unmodifiable(boundaryPolygon);
      _timer = Timer(const Duration(milliseconds: 220), () async {
        if (_disposed || _scheduledKey != key) return;
        final result = await _repository.evaluateAirspaceRemote(
          latitude: latitude,
          longitude: longitude,
          boundaryPolygon: polySnapshot,
        );
        if (_disposed || _scheduledKey != key || result == null) return;
        _cachedKey = key;
        _cachedResult = result;
        onUpdated();
      });
    }
    return fallback;
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }
}
