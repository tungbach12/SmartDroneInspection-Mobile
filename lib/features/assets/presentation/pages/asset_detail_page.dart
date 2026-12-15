import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/localization/app_localizations_context.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/core/utils/formatters.dart';
import 'package:smart_drone_inspection/features/assets/data/asset_repository.dart';
import 'package:smart_drone_inspection/features/assets/domain/airspace_zones.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:smart_drone_inspection/features/assets/presentation/widgets/polygon_preview_card.dart';
import 'package:smart_drone_inspection/features/auth/presentation/auth_error_helper.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/pages/create_service_request_page.dart';
import 'package:smart_drone_inspection/l10n/app_localizations.dart';
import 'package:smart_drone_inspection/shared/widgets/app_back_button.dart';
import 'package:smart_drone_inspection/shared/widgets/async_value_widget.dart';
import 'package:smart_drone_inspection/shared/widgets/authenticated_media.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';
import 'package:smart_drone_inspection/shared/widgets/gradient_glass_icons.dart';

class AssetDetailPage extends ConsumerStatefulWidget {
  const AssetDetailPage({super.key, required this.assetId});

  final String assetId;

  @override
  ConsumerState<AssetDetailPage> createState() => _AssetDetailPageState();
}

class _AssetDetailPageState extends ConsumerState<AssetDetailPage> {
  bool _busy = false;

  Future<void> _uploadDocument() async {
    final l10n = context.l10n;
    final file = await FilePicker.pickFile();
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;

    final lower = file.name.toLowerCase();
    final isImage =
        lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp');

    var selectedType = 'OWNERSHIP';
    if (!isImage) {
      final pickedType = await showDialog<String>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: Text(l10n.uploadDocument),
            content: DropdownButtonFormField<String>(
              initialValue: selectedType,
              decoration: InputDecoration(labelText: l10n.documentTypeLabel),
              items: [
                DropdownMenuItem(
                  value: 'OWNERSHIP',
                  child: Text(l10n.docTypeOwnership),
                ),
                DropdownMenuItem(
                  value: 'INSPECTION_HISTORY',
                  child: Text(l10n.docTypeInspectionHistory),
                ),
                DropdownMenuItem(
                  value: 'MAINTENANCE_RECORD',
                  child: Text(l10n.docTypeMaintenanceRecord),
                ),
                DropdownMenuItem(
                  value: 'OTHER',
                  child: Text(l10n.docTypeOther),
                ),
              ],
              onChanged: (v) {
                if (v != null) setDialogState(() => selectedType = v);
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, selectedType),
                child: Text(l10n.confirm),
              ),
            ],
          ),
        ),
      );
      if (pickedType == null || !mounted) return;
      selectedType = pickedType;
    } else {
      selectedType = 'ASSET_PHOTO';
    }

    setState(() => _busy = true);
    final res = await ref
        .read(assetRepositoryProvider)
        .uploadDocument(
          assetId: widget.assetId,
          bytes: bytes,
          filePath: kIsWeb ? null : file.path,
          fileName: file.name,
          documentType: selectedType,
        );
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess():
        ref.invalidate(assetDocumentsProvider(widget.assetId));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.documentUploaded)));
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _viewOrSaveDocument(AssetDocument doc) async {
    setState(() => _busy = true);
    final res = await ref
        .read(assetRepositoryProvider)
        .downloadDocumentBytes(assetId: widget.assetId, documentId: doc.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess(:final data):
        if (doc.isImage) {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(doc.fileName),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: InteractiveViewer(
                    child: Image.memory(data, fit: BoxFit.contain),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => _saveBytes(doc.fileName, data),
                  child: Text(context.l10n.download),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(context.l10n.close),
                ),
              ],
            ),
          );
        } else {
          await _saveBytes(doc.fileName, data);
        }
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _saveBytes(String fileName, Uint8List bytes) async {
    final saved = await FilePicker.saveFile(
      dialogTitle: fileName,
      fileName: fileName,
      bytes: bytes,
    );
    if (!mounted || saved == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.documentSavedTo(fileName))),
    );
  }

  Future<void> _retireAsset(Asset asset) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.retireAsset),
        content: Text(l10n.retireAssetConfirm(asset.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final res = await ref
        .read(assetListProvider.notifier)
        .retireAsset(asset.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess():
        ref.invalidate(assetDetailProvider(widget.assetId));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.assetRetiredSuccess)));
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _editAsset(Asset asset) async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController(text: asset.name);
    final locCtrl = TextEditingController(
      text: formatLocationDisplay(asset.locationText),
    );
    final latCtrl = TextEditingController(
      text: asset.latitude != null ? asset.latitude!.toString() : '',
    );
    final lonCtrl = TextEditingController(
      text: asset.longitude != null ? asset.longitude!.toString() : '',
    );
    final descCtrl = TextEditingController(text: asset.description ?? '');
    final remoteEvaluator = DebouncedAirspaceEvaluator(
      ref.read(assetRepositoryProvider),
    );
    var dialogOpen = true;

    (double?, double?, bool) parseCoords() {
      final lt = latCtrl.text.trim();
      final ln = lonCtrl.text.trim();
      if (lt.isEmpty && ln.isEmpty) return (null, null, true);
      final lat = double.tryParse(lt);
      final lon = double.tryParse(ln);
      if (lat == null ||
          lon == null ||
          lat < -90 ||
          lat > 90 ||
          lon < -180 ||
          lon > 180) {
        return (null, null, false);
      }
      return (lat, lon, true);
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final (lat, lon, validCoords) = parseCoords();
          final localEval = validCoords ? evaluateAirspace(lat, lon) : null;
          final eval = validCoords
              ? remoteEvaluator.resolveOrSchedule(
                  latitude: lat,
                  longitude: lon,
                  fallback: localEval,
                  onUpdated: () {
                    if (dialogOpen && ctx.mounted) {
                      setDialogState(() {});
                    }
                  },
                )
              : null;
          final isNoFly = eval?.isNoFly ?? false;

          return AlertDialog(
            title: Text(l10n.editAsset),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(labelText: l10n.assetName),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locCtrl,
                    decoration: InputDecoration(labelText: l10n.assetLocation),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: latCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          onChanged: (_) => setDialogState(() {}),
                          decoration: InputDecoration(
                            labelText: l10n.latitudeOptional,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: lonCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          onChanged: (_) => setDialogState(() {}),
                          decoration: InputDecoration(
                            labelText: l10n.longitudeOptional,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!validCoords) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.invalidCoordinatesError,
                      style: TextStyle(
                        color: Theme.of(ctx).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ] else if (eval != null &&
                      (eval.isNoFly || eval.isRestricted)) ...[
                    const SizedBox(height: 8),
                    Text(
                      eval.isNoFly
                          ? l10n.airspaceNoFlyBlocked(
                              eval.primaryMatch?.zone.name ?? '',
                            )
                          : l10n.airspaceRestrictedWarning(
                              eval.primaryMatch?.zone.name ?? '',
                            ),
                      style: TextStyle(
                        color: eval.isNoFly
                            ? Theme.of(ctx).colorScheme.error
                            : const Color(0xFFB45309),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.assetDescription,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: (!validCoords || isNoFly)
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );

    dialogOpen = false;
    remoteEvaluator.dispose();
    final (nextLat, nextLon, validCoords) = parseCoords();
    final nextName = nameCtrl.text.trim();
    final nextLoc = locCtrl.text.trim();
    final nextDesc = descCtrl.text.trim();
    nameCtrl.dispose();
    locCtrl.dispose();
    latCtrl.dispose();
    lonCtrl.dispose();
    descCtrl.dispose();

    if (saved != true || !validCoords || !mounted) return;
    setState(() => _busy = true);
    final res = await ref
        .read(assetListProvider.notifier)
        .updateAsset(
          asset.id,
          UpdateAssetInput(
            name: nextName,
            locationText: nextLoc,
            latitude: nextLat,
            longitude: nextLon,
            clearCoordinates: nextLat == null || nextLon == null,
            description: nextDesc,
          ),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (res is ApiSuccess<Asset>) {
      ref.invalidate(assetDetailProvider(widget.assetId));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.assetSavedSuccess)));
    } else if (res is ApiError<Asset>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeApiFailure(context, res.failure))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final langCode = Localizations.localeOf(context).languageCode;
    final assetAsync = ref.watch(assetDetailProvider(widget.assetId));
    final docsAsync = ref.watch(assetDocumentsProvider(widget.assetId));
    final categories =
        ref.watch(assetCategoriesProvider).value ?? const <AssetCategory>[];
    final categoryNames = {
      for (final c in categories) c.id: c.localizedName(langCode),
    };
    final primaryImage = docsAsync.value != null
        ? AssetPhotoThumbnail.selectPrimaryImage(docsAsync.value!)
        : null;
    final loadedAsset = assetAsync.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/assets'),
        title: Text(l10n.assetDetailTitle),
        actions: [
          if (loadedAsset != null && !loadedAsset.isRetired) ...[
            IconButton(
              key: const Key('asset-edit-btn'),
              tooltip: l10n.editAsset,
              onPressed: _busy ? null : () => _editAsset(loadedAsset),
              icon: const Icon(Icons.edit_outlined),
            ),
            PopupMenuButton<String>(
              key: const Key('asset-more-menu-btn'),
              enabled: !_busy,
              onSelected: (value) {
                if (value == 'retire') {
                  _retireAsset(loadedAsset);
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem<String>(
                  value: 'retire',
                  child: Row(
                    children: [
                      Icon(
                        Icons.block_rounded,
                        size: 18,
                        color: Theme.of(ctx).colorScheme.error,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.retireAsset,
                        style: TextStyle(
                          color: Theme.of(ctx).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      body: AsyncValueWidget<Asset>(
        value: assetAsync,
        onRetry: () => ref.invalidate(assetDetailProvider(widget.assetId)),
        builder: (asset) {
          final hasPoly = asset.boundaryPolygon.length >= 3;
          final localEval = hasPoly
              ? evaluateAirspacePolygon(asset.boundaryPolygon)
              : evaluateAirspace(asset.latitude, asset.longitude);
          final remoteEval =
              (hasPoly || (asset.latitude != null && asset.longitude != null))
              ? ref
                    .watch(
                      remoteAirspaceEvalProvider(
                        AirspaceEvalQuery(
                          latitude: asset.latitude,
                          longitude: asset.longitude,
                          boundaryPolygon: asset.boundaryPolygon,
                        ),
                      ),
                    )
                    .value
              : null;
          final effectiveEval = remoteEval ?? localEval;
          final categoryLabel = categoryNames[asset.categoryId];

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(assetDetailProvider(widget.assetId));
              ref.invalidate(assetDocumentsProvider(widget.assetId));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _AssetHeroCard(
                  asset: asset,
                  categoryLabel: categoryLabel,
                  primaryImage: primaryImage,
                  airspaceEval: effectiveEval,
                  busy: _busy,
                  onViewCover: primaryImage == null
                      ? null
                      : () => _viewOrSaveDocument(primaryImage),
                  onRequestInspection: () => pushRouteOrPage(
                    context,
                    location: Uri(
                      path: '/requests/new',
                      queryParameters: {'assetId': asset.id},
                    ).toString(),
                    fallbackBuilder: (_) =>
                        CreateServiceRequestPage(initialAssetId: asset.id),
                  ),
                ),
                if (_hasSpecsContent(asset)) ...[
                  const SizedBox(height: 12),
                  _AssetSpecsCard(
                    asset: asset,
                    isBlocked: effectiveEval?.isNoFly ?? false,
                  ),
                ],
                const SizedBox(height: 12),
                _AssetDocumentsCard(
                  assetId: widget.assetId,
                  docsAsync: docsAsync,
                  busy: _busy,
                  onRetry: () =>
                      ref.invalidate(assetDocumentsProvider(widget.assetId)),
                  onUpload: _uploadDocument,
                  onTapDoc: _viewOrSaveDocument,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

bool _hasSpecsContent(Asset asset) {
  return asset.structureHeightMeters != null ||
      asset.footprintAreaSquareMeters != null ||
      (asset.latitude != null && asset.longitude != null) ||
      (asset.description?.trim().isNotEmpty ?? false) ||
      asset.boundaryPolygon.length >= 3 ||
      asset.inspectionItems.isNotEmpty;
}

class _AssetHeroCard extends StatelessWidget {
  const _AssetHeroCard({
    required this.asset,
    required this.categoryLabel,
    required this.primaryImage,
    required this.airspaceEval,
    required this.busy,
    required this.onViewCover,
    required this.onRequestInspection,
  });

  final Asset asset;
  final String? categoryLabel;
  final AssetDocument? primaryImage;
  final AirspaceEvaluationResult? airspaceEval;
  final bool busy;
  final VoidCallback? onViewCover;
  final VoidCallback onRequestInspection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isBlocked = airspaceEval?.isNoFly ?? false;
    final isRestricted = airspaceEval?.isRestricted ?? false;
    final showRequestCta = asset.isActive && !isBlocked;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (primaryImage != null) ...[
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: busy ? null : onViewCover,
                  child: AuthenticatedBytesImage(
                    path:
                        '/assets/${asset.id}/documents/${primaryImage!.id}/content',
                    width: double.infinity,
                    height: 184,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(12),
                    fallback: const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusPill(
                  label: localizedAssetStatus(l10n, asset.status),
                  tone: statusToneForCode(asset.status),
                  showDot: true,
                ),
                if (asset.code.trim().isNotEmpty)
                  StatusPill(
                    label: asset.code.trim(),
                    tone: StatusTone.neutral,
                  ),
                if (categoryLabel != null && categoryLabel!.trim().isNotEmpty)
                  StatusPill(
                    label: categoryLabel!.trim(),
                    tone: StatusTone.primary,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              asset.name,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: Icons.place_outlined,
              text: formatLocationDisplay(asset.locationText),
            ),
            if (isBlocked || isRestricted) ...[
              const SizedBox(height: 12),
              _AirspaceCalloutBanner(
                isNoFly: isBlocked,
                message: isBlocked
                    ? l10n.airspaceNoFlyBlocked(
                        airspaceEval?.primaryMatch?.zone.code ?? '',
                      )
                    : l10n.airspaceRestrictedWarning(
                        airspaceEval?.primaryMatch?.zone.code ?? '',
                      ),
              ),
            ],
            if (showRequestCta) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('asset-request-inspection-btn'),
                  onPressed: busy ? null : onRequestInspection,
                  icon: const Icon(Icons.flight_takeoff_rounded, size: 19),
                  label: Text(l10n.requestInspectionAction),
                ),
              ),
            ],
            if (asset.isRetired) ...[
              const SizedBox(height: 10),
              Text(
                l10n.assetStatusRetired,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AirspaceCalloutBanner extends StatelessWidget {
  const _AirspaceCalloutBanner({required this.isNoFly, required this.message});

  final bool isNoFly;
  final String message;

  @override
  Widget build(BuildContext context) {
    final tone = isNoFly ? StatusTone.danger : StatusTone.warning;
    final (bg, fg) = statusColorsForTone(context, tone);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withValues(alpha: 0.32)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isNoFly
              ? const GlassAirspaceIcon(size: 20)
              : const GlassRestrictedZoneIcon(size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
                height: 1.38,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssetSpecsCard extends StatelessWidget {
  const _AssetSpecsCard({required this.asset, required this.isBlocked});

  final Asset asset;
  final bool isBlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final hasHeight = asset.structureHeightMeters != null;
    final hasArea = asset.footprintAreaSquareMeters != null;
    final hasCoords = asset.latitude != null && asset.longitude != null;
    final desc = asset.description?.trim() ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.technicalSpecsTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (hasHeight || hasArea) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (hasHeight)
                    Expanded(
                      child: _SpecMetricTile(
                        glassKind: GlassIconKind.settings,
                        label: l10n.heightLabel,
                        value:
                            '${formatMetricNumber(asset.structureHeightMeters)} m',
                      ),
                    ),
                  if (hasHeight && hasArea) const SizedBox(width: 10),
                  if (hasArea)
                    Expanded(
                      child: _SpecMetricTile(
                        glassKind: GlassIconKind.catalog,
                        label: l10n.footprintLabel,
                        value:
                            '${formatMetricNumber(asset.footprintAreaSquareMeters)} m²',
                      ),
                    ),
                ],
              ),
            ],
            if (hasCoords) ...[
              const SizedBox(height: 10),
              _InfoRow(
                icon: Icons.my_location_outlined,
                text:
                    '${l10n.coordinatesLabel}: ${asset.latitude!.toStringAsFixed(5)}, ${asset.longitude!.toStringAsFixed(5)}',
              ),
            ],
            if (desc.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.descriptionLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(desc),
            ],
            if (asset.boundaryPolygon.length >= 3) ...[
              const SizedBox(height: 12),
              PolygonPreviewCard(
                points: asset.boundaryPolygon,
                isBlocked: isBlocked,
              ),
            ],
            if (asset.inspectionItems.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.inspectionCheckpointsTitle,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final item in asset.inspectionItems)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Text(
                        item,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpecMetricTile extends StatelessWidget {
  const _SpecMetricTile({
    required this.glassKind,
    required this.label,
    required this.value,
  });

  final GlassIconKind glassKind;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlassSvgIcon(glassKind, size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _AssetDocumentsCard extends StatelessWidget {
  const _AssetDocumentsCard({
    required this.assetId,
    required this.docsAsync,
    required this.busy,
    required this.onRetry,
    required this.onUpload,
    required this.onTapDoc,
  });

  final String assetId;
  final AsyncValue<List<AssetDocument>> docsAsync;
  final bool busy;
  final VoidCallback onRetry;
  final VoidCallback onUpload;
  final ValueChanged<AssetDocument> onTapDoc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final totalDocs = docsAsync.value?.length ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    totalDocs > 0
                        ? '${l10n.documentsAndPhotosTitle} ($totalDocs)'
                        : l10n.documentsAndPhotosTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: busy ? null : onUpload,
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: Text(l10n.uploadDocument),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AsyncValueWidget<List<AssetDocument>>(
              value: docsAsync,
              onRetry: onRetry,
              builder: (docs) {
                if (docs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.noDocumentsYet,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                final imageDocs = docs.where((d) => d.isImage).toList();
                final fileDocs = docs.where((d) => !d.isImage).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imageDocs.isNotEmpty) ...[
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: imageDocs.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final doc = imageDocs[index];
                            return Tooltip(
                              message: doc.fileName,
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: busy ? null : () => onTapDoc(doc),
                                  child: Stack(
                                    children: [
                                      AuthenticatedBytesImage(
                                        path:
                                            '/assets/$assetId/documents/${doc.id}/content',
                                        width: 82,
                                        height: 82,
                                        borderRadius: BorderRadius.circular(10),
                                        fallback: Container(
                                          width: 82,
                                          height: 82,
                                          color: scheme.surfaceContainerLow,
                                          child: const Icon(
                                            Icons.image_outlined,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        right: 4,
                                        bottom: 4,
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(
                                              alpha: 0.52,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.zoom_in_rounded,
                                            size: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (fileDocs.isNotEmpty) const SizedBox(height: 12),
                    ],
                    for (var i = 0; i < fileDocs.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: LeadingGlyphBadge(
                          icon: Icons.description_outlined,
                          tone: StatusTone.primary,
                          size: 38,
                        ),
                        title: Text(
                          fileDocs[i].fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${_localizedAssetDocType(l10n, fileDocs[i].documentType)} · ${formatBytes(fileDocs[i].sizeBytes)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: IconButton(
                          onPressed: busy ? null : () => onTapDoc(fileDocs[i]),
                          icon: const Icon(Icons.download_rounded),
                        ),
                        onTap: busy ? null : () => onTapDoc(fileDocs[i]),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _localizedAssetDocType(AppLocalizations l10n, String rawType) {
  return switch (rawType.toUpperCase()) {
    'ASSET_PHOTO' => l10n.docTypeAssetPhoto,
    'OWNERSHIP' => l10n.docTypeOwnership,
    'INSPECTION_HISTORY' => l10n.docTypeInspectionHistory,
    'MAINTENANCE_RECORD' => l10n.docTypeMaintenanceRecord,
    'OTHER' => l10n.docTypeOther,
    _ => rawType,
  };
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }
}
