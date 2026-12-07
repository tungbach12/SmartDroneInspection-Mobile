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
import 'package:smart_drone_inspection/shared/widgets/async_value_widget.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';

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
        if (doc.contentType.startsWith('image/')) {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(doc.fileName),
              content: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(data, fit: BoxFit.contain),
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
    final assetAsync = ref.watch(assetDetailProvider(widget.assetId));
    final docsAsync = ref.watch(assetDocumentsProvider(widget.assetId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.assetsTitle)),
      body: AsyncValueWidget<Asset>(
        value: assetAsync,
        onRetry: () => ref.invalidate(assetDetailProvider(widget.assetId)),
        builder: (asset) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(assetDetailProvider(widget.assetId));
            ref.invalidate(assetDocumentsProvider(widget.assetId));
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  asset.name,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  asset.code,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          StatusPill(
                            label: localizedAssetStatus(l10n, asset.status),
                            tone: statusToneForCode(asset.status),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.place_outlined,
                        text: formatLocationDisplay(asset.locationText),
                      ),
                      Builder(
                        builder: (context) {
                          final hasPoly = asset.boundaryPolygon.length >= 3;
                          final localEval = hasPoly
                              ? evaluateAirspacePolygon(asset.boundaryPolygon)
                              : evaluateAirspace(
                                  asset.latitude,
                                  asset.longitude,
                                );
                          final remoteEval =
                              (hasPoly ||
                                  (asset.latitude != null &&
                                      asset.longitude != null))
                              ? ref
                                    .watch(
                                      remoteAirspaceEvalProvider(
                                        AirspaceEvalQuery(
                                          latitude: asset.latitude,
                                          longitude: asset.longitude,
                                          boundaryPolygon:
                                              asset.boundaryPolygon,
                                        ),
                                      ),
                                    )
                                    .value
                              : null;
                          final effectiveEval = remoteEval ?? localEval;
                          if (effectiveEval == null ||
                              (!effectiveEval.isNoFly &&
                                  !effectiveEval.isRestricted)) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: StatusPill(
                              label: effectiveEval.isNoFly
                                  ? l10n.airspaceNoFlyBlocked(
                                      effectiveEval.primaryMatch?.zone.code ??
                                          '',
                                    )
                                  : l10n.airspaceRestrictedWarning(
                                      effectiveEval.primaryMatch?.zone.code ??
                                          '',
                                    ),
                              tone: effectiveEval.isNoFly
                                  ? StatusTone.danger
                                  : StatusTone.warning,
                            ),
                          );
                        },
                      ),
                      if (asset.boundaryPolygon.length >= 3) ...[
                        const SizedBox(height: 10),
                        PolygonPreviewCard(
                          points: asset.boundaryPolygon,
                          isBlocked:
                              (ref
                                          .watch(
                                            remoteAirspaceEvalProvider(
                                              AirspaceEvalQuery(
                                                latitude: asset.latitude,
                                                longitude: asset.longitude,
                                                boundaryPolygon:
                                                    asset.boundaryPolygon,
                                              ),
                                            ),
                                          )
                                          .value ??
                                      evaluateAirspacePolygon(
                                        asset.boundaryPolygon,
                                      ))
                                  ?.isNoFly ??
                              false,
                        ),
                      ],
                      if (asset.structureHeightMeters != null ||
                          asset.footprintAreaSquareMeters != null) ...[
                        const SizedBox(height: 6),
                        _InfoRow(
                          icon: Icons.straighten_rounded,
                          text: [
                            if (asset.structureHeightMeters != null)
                              '${asset.structureHeightMeters} m',
                            if (asset.footprintAreaSquareMeters != null)
                              '${asset.footprintAreaSquareMeters} m²',
                          ].join(' · '),
                        ),
                      ],
                      if (asset.description != null &&
                          asset.description!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(asset.description!),
                      ],
                      if (!asset.isRetired) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () => _editAsset(asset),
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: Text(l10n.editAsset),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () => _retireAsset(asset),
                                icon: Icon(
                                  Icons.block_rounded,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                label: Text(
                                  l10n.retireAsset,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.assetDocuments,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: _busy ? null : _uploadDocument,
                            icon: const Icon(
                              Icons.upload_file_rounded,
                              size: 18,
                            ),
                            label: Text(l10n.uploadDocument),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AsyncValueWidget<List<AssetDocument>>(
                        value: docsAsync,
                        onRetry: () => ref.invalidate(
                          assetDocumentsProvider(widget.assetId),
                        ),
                        builder: (docs) {
                          if (docs.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(l10n.noDocumentsYet),
                            );
                          }
                          return Column(
                            children: [
                              for (final doc in docs)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    doc.contentType.startsWith('image/')
                                        ? Icons.image_outlined
                                        : Icons.description_outlined,
                                  ),
                                  title: Text(doc.fileName),
                                  subtitle: Text(
                                    '${doc.documentType} · ${formatBytes(doc.sizeBytes)}',
                                  ),
                                  trailing: IconButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _viewOrSaveDocument(doc),
                                    icon: const Icon(Icons.download_rounded),
                                  ),
                                  onTap: _busy
                                      ? null
                                      : () => _viewOrSaveDocument(doc),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }
}
