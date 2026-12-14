import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_drone_inspection/core/localization/app_localizations_context.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/core/utils/formatters.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:smart_drone_inspection/features/auth/presentation/auth_error_helper.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/service_request.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/providers/contract_providers.dart';
import 'package:smart_drone_inspection/shared/widgets/app_back_button.dart';

class CreateServiceRequestPage extends ConsumerStatefulWidget {
  const CreateServiceRequestPage({
    super.key,
    this.sourceInspectionId,
    this.initialAssetId,
  });

  final String? sourceInspectionId;
  final String? initialAssetId;

  @override
  ConsumerState<CreateServiceRequestPage> createState() =>
      _CreateServiceRequestPageState();
}

class _CreateServiceRequestPageState
    extends ConsumerState<CreateServiceRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _occurrenceCount = TextEditingController(text: '3');

  List<String> _selectedAssetIds = <String>[];
  String _requestType = 'ONE_TIME';
  int _recurrenceMonths = 3;
  String _windowStart = '08:00';
  String _windowEnd = '17:00';
  DateTime? _selectedDate;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _occurrenceCount.dispose();
    super.dispose();
  }

  String _isoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate(int leadDays) async {
    final minDate = earliestAllowedRequestDate(null, leadDays);
    final current = _selectedDate ?? minDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(minDate) ? minDate : current,
      firstDate: minDate,
      lastDate: minDate.add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  bool get _isReinspection =>
      widget.sourceInspectionId != null &&
      widget.sourceInspectionId!.trim().isNotEmpty;

  bool get _isAssetLocked =>
      _isReinspection &&
      widget.initialAssetId != null &&
      widget.initialAssetId!.trim().isNotEmpty;

  Future<void> _submit(int leadDays, Set<String> activeAssetIds) async {
    if (!_formKey.currentState!.validate() || _selectedAssetIds.isEmpty) {
      return;
    }
    if (!_isReinspection &&
        _selectedAssetIds.any((id) => activeAssetIds.contains(id))) {
      setState(() => _error = context.l10n.assetAlreadyHasActiveRequest);
      return;
    }
    final minDate = earliestAllowedRequestDate(null, leadDays);
    final effectiveDate = _selectedDate ?? minDate;
    if (effectiveDate.isBefore(minDate)) {
      setState(() => _error = context.l10n.leadTimeDaysError(leadDays));
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final count = !_isReinspection && _requestType == 'RECURRING'
        ? int.tryParse(_occurrenceCount.text.trim()) ?? 2
        : null;

    final res = await ref
        .read(serviceRequestsProvider.notifier)
        .createRequest(
          CreateServiceRequestInput(
            assetId: _selectedAssetIds.first,
            assetIds: _selectedAssetIds,
            sourceInspectionId: widget.sourceInspectionId,
            description: _description.text.trim(),
            requestedFrom: _isoDate(effectiveDate),
            requestedUntil: _isoDate(effectiveDate),
            windowStart: _windowStart,
            windowEnd: _windowEnd,
            requestType: _isReinspection ? 'ONE_TIME' : _requestType,
            recurrenceUnit: !_isReinspection && _requestType == 'RECURRING'
                ? 'MONTH'
                : null,
            recurrenceInterval: !_isReinspection && _requestType == 'RECURRING'
                ? _recurrenceMonths
                : null,
            occurrenceCount: _isReinspection ? null : count,
          ),
        );
    if (!mounted) return;
    setState(() => _submitting = false);

    switch (res) {
      case ApiSuccess(:final data):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.requestCreatedSuccess)),
        );
        if (context.canPop()) {
          context.pushReplacement('/requests/${data.id}');
        } else {
          context.go('/requests/${data.id}');
        }
      case ApiError(:final failure):
        setState(() => _error = describeApiFailure(context, failure));
    }
  }

  Future<void> _pickAssetModal(
    List<Asset> assets,
    Set<String> activeAssetIds,
  ) async {
    final l10n = context.l10n;
    var query = '';
    final chosen = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final draftIds = Set<String>.from(_selectedAssetIds);
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final q = query.trim().toLowerCase();
            final matches = q.isEmpty
                ? assets
                : assets
                      .where(
                        (a) =>
                            a.name.toLowerCase().contains(q) ||
                            a.code.toLowerCase().contains(q) ||
                            formatLocationDisplay(a.locationText)
                                .toLowerCase()
                                .contains(q),
                      )
                      .toList();
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              minChildSize: 0.45,
              maxChildSize: 0.92,
              builder: (ctx, controller) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.selectAsset,
                            style: Theme.of(ctx).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (!_isReinspection)
                          FilledButton.tonal(
                            onPressed: draftIds.isEmpty
                                ? null
                                : () =>
                                      Navigator.of(ctx).pop(draftIds.toList()),
                            child: Text('OK (${draftIds.length})'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      autofocus: false,
                      onChanged: (val) => setSheetState(() => query = val),
                      decoration: InputDecoration(
                        hintText: l10n.selectAssetSearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.separated(
                        controller: controller,
                        itemCount: matches.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (ctx, index) {
                          final asset = matches[index];
                          final hasActiveReq =
                              !_isReinspection &&
                              activeAssetIds.contains(asset.id);
                          final isSelected = draftIds.contains(asset.id);
                          return ListTile(
                            enabled: !hasActiveReq,
                            selected: isSelected,
                            leading: !_isReinspection
                                ? Checkbox(
                                    value: isSelected,
                                    onChanged: hasActiveReq
                                        ? null
                                        : (_) => setSheetState(() {
                                            if (isSelected) {
                                              draftIds.remove(asset.id);
                                            } else {
                                              draftIds.add(asset.id);
                                            }
                                          }),
                                  )
                                : null,
                            title: Text('${asset.name} (${asset.code})'),
                            subtitle: Text(
                              formatLocationDisplay(asset.locationText),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: hasActiveReq
                                ? Chip(
                                    label: Text(
                                      l10n.activeRequestTag,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  )
                                : _isReinspection && isSelected
                                ? const Icon(Icons.check_circle_rounded)
                                : null,
                            onTap: hasActiveReq
                                ? null
                                : () {
                                    if (_isReinspection) {
                                      Navigator.of(ctx).pop([asset.id]);
                                      return;
                                    }
                                    setSheetState(() {
                                      if (isSelected) {
                                        draftIds.remove(asset.id);
                                      } else {
                                        draftIds.add(asset.id);
                                      }
                                    });
                                  },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (chosen != null && chosen.isNotEmpty && mounted) {
      setState(() => _selectedAssetIds = chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final assets = (ref.watch(assetListProvider).value ?? const <Asset>[])
        .where((a) => a.isActive)
        .toList();
    final requests =
        ref.watch(serviceRequestsProvider).value ?? const <ServiceRequest>[];
    final activeAssetIds = {
      for (final req in requests)
        if (req.effectiveStatus.toUpperCase() != 'CANCELLED') ...[
          if (req.assetId.isNotEmpty) req.assetId,
          ...req.assetIds,
        ],
    };

    if (_selectedAssetIds.isEmpty && assets.isNotEmpty) {
      final preferred = widget.initialAssetId;
      if (preferred != null && assets.any((a) => a.id == preferred)) {
        _selectedAssetIds = [preferred];
      } else {
        final available = assets.where((a) => !activeAssetIds.contains(a.id));
        _selectedAssetIds = available.isNotEmpty
            ? [available.first.id]
            : [assets.first.id];
      }
    }
    final selectedAssets = assets
        .where((a) => _selectedAssetIds.contains(a.id))
        .toList();
    final selectedAssetBlocked =
        !_isReinspection &&
        _selectedAssetIds.any((id) => activeAssetIds.contains(id));

    final leadDays =
        ref.watch(serviceRequestLeadDaysProvider).value ??
        minimumInspectionLeadDays;
    final minDate = earliestAllowedRequestDate(null, leadDays);
    final effectiveSelectedDate =
        (_selectedDate == null || _selectedDate!.isBefore(minDate))
        ? minDate
        : _selectedDate!;
    final earliestStr = _isoDate(minDate);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/requests'),
        title: Text(l10n.newServiceRequest),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: assets.isEmpty
              ? Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.noActiveAssetsForRequest),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.go('/assets'),
                          child: Text(l10n.registerAsset),
                        ),
                      ],
                    ),
                  ),
                )
              : Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_isReinspection) ...[
                            Container(
                              key: const Key('reinspection-request-banner'),
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                l10n.reinspectionRequestBanner,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.error
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                          InkWell(
                            key: const Key('asset-picker-field'),
                            borderRadius: BorderRadius.circular(12),
                            onTap: _isAssetLocked
                                ? null
                                : () => _pickAssetModal(assets, activeAssetIds),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: l10n.selectAsset,
                                suffixIcon: _isAssetLocked
                                    ? const Icon(Icons.lock_outline_rounded)
                                    : const Icon(Icons.expand_more_rounded),
                                errorText: selectedAssetBlocked
                                    ? l10n.assetAlreadyHasActiveRequest
                                    : null,
                              ),
                              child: Text(
                                selectedAssets.length == 1
                                    ? '${selectedAssets.first.name} (${selectedAssets.first.code})'
                                    : selectedAssets.length > 1
                                    ? '${selectedAssets.first.name} +${selectedAssets.length - 1}'
                                    : l10n.selectAsset,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ),
                          if (selectedAssets.length > 1) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: selectedAssets
                                  .map(
                                    (a) => Chip(
                                      visualDensity: VisualDensity.compact,
                                      label: Text(
                                        '${a.code} · ${a.name}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      onDeleted: () => setState(() {
                                        if (_selectedAssetIds.length > 1) {
                                          _selectedAssetIds.remove(a.id);
                                        }
                                      }),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (!_isReinspection) ...[
                            const SizedBox(height: 14),
                            Text(
                              l10n.requestTypeLabel,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            SegmentedButton<String>(
                              segments: [
                                ButtonSegment(
                                  value: 'ONE_TIME',
                                  label: Text(l10n.requestTypeOneTime),
                                ),
                                ButtonSegment(
                                  value: 'RECURRING',
                                  label: Text(l10n.requestTypeRecurring),
                                ),
                              ],
                              selected: {_requestType},
                              onSelectionChanged: (set) {
                                setState(() => _requestType = set.first);
                              },
                            ),
                          ],
                          const SizedBox(height: 14),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.preferredStartDate),
                            subtitle: Text(
                              '${_isoDate(effectiveSelectedDate)} · ${l10n.leadTime20DaysNotice(leadDays, earliestStr)}',
                            ),
                            trailing: const Icon(Icons.calendar_month_rounded),
                            onTap: () => _pickDate(leadDays),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _windowStart,
                                  decoration: InputDecoration(
                                    labelText: '${l10n.timeWindowLabel} (From)',
                                  ),
                                  items:
                                      const [
                                            '07:00',
                                            '08:00',
                                            '09:00',
                                            '13:00',
                                            '14:00',
                                          ]
                                          .map(
                                            (h) => DropdownMenuItem(
                                              value: h,
                                              child: Text(h),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _windowStart = v);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _windowEnd,
                                  decoration: InputDecoration(
                                    labelText: '${l10n.timeWindowLabel} (To)',
                                  ),
                                  items:
                                      const [
                                            '11:00',
                                            '12:00',
                                            '16:00',
                                            '17:00',
                                            '18:00',
                                          ]
                                          .map(
                                            (h) => DropdownMenuItem(
                                              value: h,
                                              child: Text(h),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _windowEnd = v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (!_isReinspection &&
                              _requestType == 'RECURRING') ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _recurrenceMonths,
                                    decoration: InputDecoration(
                                      labelText: l10n.recurrenceMonthsLabel,
                                    ),
                                    items: const [1, 3, 6, 9, 12]
                                        .map(
                                          (m) => DropdownMenuItem(
                                            value: m,
                                            child: Text('$m'),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _recurrenceMonths = v);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _occurrenceCount,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: l10n.occurrenceCountLabel,
                                    ),
                                    validator: (v) {
                                      final n = int.tryParse(v ?? '');
                                      if (n == null || n < 2 || n > 100) {
                                        return '2 - 100';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _description,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: l10n.scopeDescriptionLabel,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.required
                                : null,
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            key: const Key('submit-service-request-btn'),
                            onPressed: _submitting || selectedAssetBlocked
                                ? null
                                : () => _submit(leadDays, activeAssetIds),
                            child: Text(
                              _submitting ? l10n.submitting : l10n.confirm,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
