import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/localization/app_localizations_context.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/core/utils/formatters.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:smart_drone_inspection/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:smart_drone_inspection/features/auth/presentation/auth_error_helper.dart';
import 'package:smart_drone_inspection/features/auth/presentation/providers/session_provider.dart';
import 'package:smart_drone_inspection/features/contracts/data/contract_repository.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/service_request.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/pages/order_chat_page.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/providers/contract_providers.dart';
import 'package:smart_drone_inspection/features/inspections/presentation/inspection_detail_page.dart';
import 'package:smart_drone_inspection/features/inspections/presentation/widgets/sepay_qr_dialog.dart';
import 'package:smart_drone_inspection/shared/widgets/app_back_button.dart';
import 'package:smart_drone_inspection/shared/widgets/async_value_widget.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';
import 'package:smart_drone_inspection/shared/widgets/gradient_glass_icons.dart';
import 'package:url_launcher/url_launcher.dart';

class ServiceRequestDetailPage extends ConsumerStatefulWidget {
  const ServiceRequestDetailPage({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<ServiceRequestDetailPage> createState() =>
      _ServiceRequestDetailPageState();
}

class _ServiceRequestDetailPageState
    extends ConsumerState<ServiceRequestDetailPage> {
  bool _busy = false;

  Future<void> _acceptQuote(ServiceRequest request) async {
    final quote = request.currentQuote;
    if (quote == null) return;
    final l10n = context.l10n;
    final buildingCount = request.requestAssets.isNotEmpty
        ? request.requestAssets.length
        : (request.assetIds.isNotEmpty ? request.assetIds.length : 1);
    final isPerAssetMulti =
        buildingCount > 1 &&
        (quote.perAssetPricing ||
            quote.assetBreakdowns.length > 1 ||
            (quote.cycleTotalVnd != null && quote.cycleTotalVnd! > 0));
    final amountText = isPerAssetMulti
        ? formatVnd(request.computeContractTotalVnd())
        : (quote.pricePerOccurrenceVnd != null
              ? formatVnd(quote.pricePerOccurrenceVnd)
              : '\$${quote.pricePerOccurrenceUsd.toStringAsFixed(2)}');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.acceptQuote),
        content: Text(l10n.acceptQuoteConfirm(amountText)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final res = await ref
        .read(contractRepositoryProvider)
        .acceptQuote(requestId: request.id, quoteRowVersion: quote.rowVersion);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess():
        ref.invalidate(serviceRequestDetailProvider(widget.requestId));
        ref.read(serviceRequestsProvider.notifier).refresh();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.quoteAcceptedSuccess)));
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _downloadSignedContract(ServiceRequest request) async {
    setState(() => _busy = true);
    final res = await ref
        .read(contractRepositoryProvider)
        .downloadSignedContractBytes(request.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess(:final data):
        final fileName = request.contractFileName ?? 'signed-contract.pdf';
        final saved = await FilePicker.saveFile(
          dialogTitle: fileName,
          fileName: fileName,
          bytes: data,
        );
        if (!mounted || saved == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.documentSavedTo(fileName))),
        );
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _payDepositWithSepay(ServiceRequest request) async {
    setState(() => _busy = true);
    final repo = ref.read(contractRepositoryProvider);
    final res = await repo.createDepositSepayLink(request.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess(:final data):
        ref.invalidate(serviceRequestDetailProvider(widget.requestId));
        await showDialog<bool>(
          context: context,
          builder: (_) => SepayQrDialog(
            details: data,
            checkPaymentStatus: () =>
                repo.checkDepositPaymentStatus(request.id),
            onMockPay: () => repo.mockConfirmDepositSepayPayment(request.id),
            onSettled: () {
              if (!mounted) return;
              ref.invalidate(serviceRequestDetailProvider(widget.requestId));
              ref.read(serviceRequestsProvider.notifier).refresh();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.depositPaidBanner)),
              );
            },
          ),
        );
        if (mounted) {
          ref.invalidate(serviceRequestDetailProvider(widget.requestId));
          ref.read(serviceRequestsProvider.notifier).refresh();
        }
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _payDepositWithVnpay(ServiceRequest request) async {
    setState(() => _busy = true);
    final res = await ref
        .read(contractRepositoryProvider)
        .createDepositVnpayUrl(request.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess(:final data):
        final uri = Uri.tryParse(data.checkoutUrl);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        ref.invalidate(serviceRequestDetailProvider(widget.requestId));
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _cancelPendingDeposit(ServiceRequest request) async {
    setState(() => _busy = true);
    final res = await ref
        .read(contractRepositoryProvider)
        .cancelUnpaidDepositOrder(request.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess():
        ref.invalidate(serviceRequestDetailProvider(widget.requestId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.paymentOrderCleared)),
        );
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  bool _isImageReceipt(ServiceRequest request) {
    final ct = (request.depositReceiptContentType ?? '').toLowerCase();
    if (ct.startsWith('image/')) return true;
    final name = (request.depositReceiptFileName ?? '').toLowerCase();
    return name.endsWith('.png') ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.webp');
  }

  Future<void> _previewDepositReceipt(ServiceRequest request) async {
    setState(() => _busy = true);
    final res = await ref
        .read(contractRepositoryProvider)
        .downloadDepositReceiptBytes(request.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess(:final data):
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(
              request.depositReceiptFileName ?? context.l10n.viewReceiptAction,
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: InteractiveViewer(
                child: Image.memory(data, fit: BoxFit.contain),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  MaterialLocalizations.of(dialogContext).closeButtonLabel,
                ),
              ),
            ],
          ),
        );
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  Future<void> _downloadDepositReceipt(ServiceRequest request) async {
    setState(() => _busy = true);
    final res = await ref
        .read(contractRepositoryProvider)
        .downloadDepositReceiptBytes(request.id);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess(:final data):
        final shortId = request.id.length > 8
            ? request.id.substring(0, 8)
            : request.id;
        final fileName =
            request.depositReceiptFileName ??
            'contract-deposit-receipt-$shortId.pdf';
        final saved = await FilePicker.saveFile(
          dialogTitle: fileName,
          fileName: fileName,
          bytes: data,
        );
        if (!mounted || saved == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.documentSavedTo(fileName))),
        );
      case ApiError(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeApiFailure(context, failure))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reqAsync = ref.watch(serviceRequestDetailProvider(widget.requestId));
    final assets = ref.watch(assetListProvider).value ?? const <Asset>[];
    final assetById = {for (final a in assets) a.id: a};
    final currentUserId = ref.watch(authNotifierProvider).value?.user?.id;
    final policyDepositRate =
        ref.watch(contractDepositRateProvider).value ?? 30.0;
    final loadedReq = reqAsync.value;
    final unreadCount = loadedReq?.unreadCountForUser(currentUserId) ?? 0;

    void openOrderChat() => pushRouteOrPage(
      context,
      location: '/requests/${widget.requestId}/chat',
      fallbackBuilder: (_) => OrderChatPage(requestId: widget.requestId),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/requests'),
        title: Text(l10n.requestDetailsTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              key: const Key('service-request-chat-btn'),
              tooltip: l10n.orderChatTitle,
              onPressed: openOrderChat,
              icon: Badge.count(
                count: unreadCount,
                isLabelVisible: unreadCount > 0,
                child: const GlassChatIcon(size: 21),
              ),
            ),
          ),
        ],
      ),
      body: AsyncValueWidget<ServiceRequest>(
        value: reqAsync,
        onRetry: () =>
            ref.invalidate(serviceRequestDetailProvider(widget.requestId)),
        builder: (req) {
          final effectiveStatus = req.effectiveStatus;
          final asset = assetById[req.assetId];
          final hasContract =
              req.contractFileName != null && req.contractFileName!.isNotEmpty;
          final showContractCard =
              hasContract ||
              (effectiveStatus != 'OPEN' && effectiveStatus != 'QUOTED');
          final showDepositCard = hasContract && req.depositStatus != null;

          final summaryCard = _RequestSummaryCard(
            req: req,
            primaryAsset: asset,
            assetById: assetById,
            effectiveStatus: effectiveStatus,
            unreadCount: unreadCount,
            onOpenChat: openOrderChat,
            onOpenAsset: (assetId) => pushRouteOrPage(
              context,
              location: '/assets/$assetId',
              fallbackBuilder: (_) => AssetDetailPage(assetId: assetId),
            ),
          );

          final quoteCard = _QuotationSectionCard(
            req: req,
            effectiveStatus: effectiveStatus,
            policyDepositRate: policyDepositRate,
            busy: _busy,
            initiallyExpanded:
                effectiveStatus == 'OPEN' || effectiveStatus == 'QUOTED',
            onAcceptQuote: () => _acceptQuote(req),
            onOpenChat: openOrderChat,
          );

          final contractCard = showContractCard
              ? _SignedContractCard(
                  request: req,
                  busy: _busy,
                  onDownloadContract: () => _downloadSignedContract(req),
                )
              : null;

          final depositCard = showDepositCard
              ? _ContractDepositMobileCard(
                  request: req,
                  busy: _busy,
                  onPaySepay: () => _payDepositWithSepay(req),
                  onPayVnpay: () => _payDepositWithVnpay(req),
                  onCancelOrder: () => _cancelPendingDeposit(req),
                  onPreviewReceipt: _isImageReceipt(req)
                      ? () => _previewDepositReceipt(req)
                      : null,
                  onDownloadReceipt: () => _downloadDepositReceipt(req),
                )
              : null;

          final occurrencesCard = req.occurrences.isNotEmpty
              ? _OccurrencesSectionCard(
                  request: req,
                  onOpenInspection: (occ, occPay) {
                    final tabQuery =
                        occ.reportAcceptedAt != null || occPay == 'PAID'
                        ? 1
                        : 0;
                    pushRouteOrPage(
                      context,
                      location: tabQuery == 1
                          ? '/inspections/${occ.inspectionId}?tab=1'
                          : '/inspections/${occ.inspectionId}',
                      fallbackBuilder: (_) => InspectionDetailPage(
                        inspectionId: occ.inspectionId!,
                        initialTab: tabQuery,
                      ),
                    );
                  },
                )
              : null;

          final prioritizeDispatch =
              effectiveStatus == 'ASSIGNED' &&
              occurrencesCard != null &&
              req.depositStatus != 'PENDING';
          final prioritizeDeposit =
              depositCard != null && req.depositStatus != 'PAID';

          final orderedSections = <Widget>[
            summaryCard,
            if (prioritizeDispatch) ...[
              occurrencesCard,
              ?depositCard,
              ?contractCard,
              quoteCard,
            ] else if (prioritizeDeposit) ...[
              depositCard,
              ?contractCard,
              ?occurrencesCard,
              quoteCard,
            ] else if (effectiveStatus == 'OPEN' ||
                effectiveStatus == 'QUOTED') ...[
              quoteCard,
              if (contractCard != null)
                contractCard
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.contractReadyAfterAccept,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ?occurrencesCard,
            ] else ...[
              ?contractCard,
              ?depositCard,
              ?occurrencesCard,
              quoteCard,
            ],
          ];

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(serviceRequestDetailProvider(widget.requestId));
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              itemCount: orderedSections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) => orderedSections[index],
            ),
          );
        },
      ),
    );
  }
}

class _RequestSummaryCard extends StatelessWidget {
  const _RequestSummaryCard({
    required this.req,
    required this.primaryAsset,
    required this.assetById,
    required this.effectiveStatus,
    required this.unreadCount,
    required this.onOpenChat,
    required this.onOpenAsset,
  });

  final ServiceRequest req;
  final Asset? primaryAsset;
  final Map<String, Asset> assetById;
  final String effectiveStatus;
  final int unreadCount;
  final VoidCallback onOpenChat;
  final ValueChanged<String> onOpenAsset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final buildingCount = req.requestAssets.isNotEmpty
        ? req.requestAssets.length
        : (req.assetIds.isNotEmpty ? req.assetIds.length : 1);

    final primaryName =
        (req.requestAssets.isNotEmpty
            ? req.requestAssets.first.assetName
            : null) ??
        primaryAsset?.name;
    final titleText = primaryName != null && primaryName.trim().isNotEmpty
        ? (buildingCount > 1
              ? '$primaryName (+${buildingCount - 1})'
              : (primaryAsset?.code.trim().isNotEmpty == true
                    ? '$primaryName (${primaryAsset!.code})'
                    : primaryName))
        : '#${req.id.substring(0, 8)}';

    final scheduleLabel = req.requestType == 'RECURRING'
        ? '${l10n.requestTypeRecurring}${req.occurrenceCount != null ? ' · ${req.occurrenceCount}×' : ''}'
        : l10n.requestTypeOneTime;

    final rawDesc = req.description.trim();
    final showDescription =
        rawDesc.isNotEmpty &&
        rawDesc.toLowerCase() != titleText.toLowerCase() &&
        !(primaryName != null &&
            rawDesc.toLowerCase().startsWith(primaryName.toLowerCase()) &&
            rawDesc.toLowerCase().contains('inspection'));

    final assetLinks = <({String id, String label})>[
      if (req.requestAssets.isNotEmpty)
        for (final item in req.requestAssets)
          (
            id: item.assetId,
            label: [
              if (item.assetCode?.trim().isNotEmpty ?? false) item.assetCode!,
              if (item.assetName?.trim().isNotEmpty ?? false) item.assetName!,
            ].join(' · '),
          )
      else if (primaryAsset != null)
        (
          id: primaryAsset!.id,
          label: '${primaryAsset!.code} · ${primaryAsset!.name}',
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusPill(
                  label: localizedServiceRequestStatus(l10n, effectiveStatus),
                  tone: statusToneForCode(effectiveStatus),
                  showDot: true,
                ),
                StatusPill(label: scheduleLabel, tone: StatusTone.neutral),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              titleText,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const GlassScheduleIcon(size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${formatDateShort(req.requestedFrom)} · ${formatClockShort(req.windowStart)}–${formatClockShort(req.windowEnd)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            if (showDescription) ...[
              const SizedBox(height: 8),
              Text(rawDesc, style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (assetLinks.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final entry in assetLinks)
                    InkWell(
                      onTap: () => onOpenAsset(entry.id),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GlassAssetIcon(size: 15),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                entry.label.isNotEmpty
                                    ? entry.label
                                    : (assetById[entry.id]?.name ?? entry.id),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 15,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            _RequestStageStrip(status: effectiveStatus),
            if (unreadCount > 0) ...[
              const SizedBox(height: 12),
              Material(
                color: statusColorsForTone(context, StatusTone.warning).$1,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: onOpenChat,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const GlassChatIcon(size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${l10n.orderChatTitle} · ${l10n.unreadMessagesBadge(unreadCount)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: statusColorsForTone(
                                    context,
                                    StatusTone.warning,
                                  ).$2,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: statusColorsForTone(
                            context,
                            StatusTone.warning,
                          ).$2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuotationSectionCard extends StatelessWidget {
  const _QuotationSectionCard({
    required this.req,
    required this.effectiveStatus,
    required this.policyDepositRate,
    required this.busy,
    required this.initiallyExpanded,
    required this.onAcceptQuote,
    required this.onOpenChat,
  });

  final ServiceRequest req;
  final String effectiveStatus;
  final double policyDepositRate;
  final bool busy;
  final bool initiallyExpanded;
  final VoidCallback onAcceptQuote;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final quote = req.currentQuote;

    if (quote == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.quoteSectionTitle,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                effectiveStatus == 'OPEN'
                    ? l10n.quoteAwaitingNotice
                    : l10n.noQuoteYet,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (effectiveStatus == 'OPEN') ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onOpenChat,
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: Text(l10n.orderChatTitle),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final buildingCount = req.requestAssets.isNotEmpty
        ? req.requestAssets.length
        : 1;
    final isPerAssetMulti =
        buildingCount > 1 &&
        (quote.perAssetPricing || quote.assetBreakdowns.length > 1);
    final totalFormatted = isPerAssetMulti
        ? formatVnd(quote.resolveCycleTotalVnd(buildingCount))
        : (quote.pricePerOccurrenceVnd != null
              ? formatVnd(quote.pricePerOccurrenceVnd)
              : '\$${quote.pricePerOccurrenceUsd.toStringAsFixed(2)}');

    final rate = req.resolveDepositRate(fallbackRate: policyDepositRate);
    final previewDeposit = req.computeDepositAmount(
      fallbackRate: policyDepositRate,
    );
    final rateStr = rate == rate.roundToDouble()
        ? rate.toInt().toString()
        : rate.toStringAsFixed(2);

    final heroAndItems = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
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
                  Expanded(
                    child: Text(
                      isPerAssetMulti
                          ? l10n.quoteCycleTotalLabel(buildingCount)
                          : l10n.quoteAmountLabel,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    totalFormatted,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              if (isPerAssetMulti &&
                  req.requestType == 'RECURRING' &&
                  (req.occurrenceCount ?? 1) > 1) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.quoteTotalContractLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      formatVnd(req.computeContractTotalVnd()),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
              if (quote.firstOccurrenceStartAt.isNotEmpty ||
                  quote.firstOccurrenceEndAt.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '${l10n.firstWindowLabel}: ${formatDateTimeShort(quote.firstOccurrenceStartAt)} → ${formatDateTimeShort(quote.firstOccurrenceEndAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (effectiveStatus == 'QUOTED' &&
                  rate > 0 &&
                  previewDeposit > 0) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.depositPolicyQuoteLine(
                    rateStr,
                    formatVnd(previewDeposit),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (effectiveStatus == 'QUOTED') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('accept-quote-btn'),
                    onPressed: busy ? null : onAcceptQuote,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(l10n.acceptQuote),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (isPerAssetMulti) ...[
          const SizedBox(height: 12),
          Text(
            l10n.quoteBreakdownByBuilding,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          for (final breakdown in quote.assetBreakdowns)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ExpansionTile(
                dense: true,
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  breakdown.assetCode != null
                      ? '${breakdown.assetCode} · ${breakdown.assetName ?? ''}'
                            .trim()
                      : (breakdown.assetName ?? breakdown.assetId),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  breakdown.sharedAllocatedVnd > 0
                      ? '${l10n.quoteItemsCount(breakdown.itemCount)} · +${formatVnd(breakdown.sharedAllocatedVnd)} ${l10n.quoteAllocatedSharedFee}'
                      : l10n.quoteItemsCount(breakdown.itemCount),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: Text(
                  formatVnd(breakdown.totalVnd),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                children: [
                  for (final item in quote.lineItems.where(
                    (li) => li.assetId == breakdown.assetId,
                  ))
                    _QuoteLineRow(item: item),
                  if (breakdown.sharedAllocatedVnd > 0) ...[
                    const Divider(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.quoteAllocatedSharedFee,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '+${formatVnd(breakdown.sharedAllocatedVnd)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          if (quote.lineItems.any((li) => li.assetId == null)) ...[
            const SizedBox(height: 4),
            Text(
              l10n.quoteSharedFeeLabel,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            for (final item in quote.lineItems.where(
              (li) => li.assetId == null,
            ))
              _QuoteLineRow(item: item),
          ],
        ] else if (quote.lineItems.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            l10n.lineItemsSummaryTitle(quote.lineItems.length),
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < quote.lineItems.length; i++) ...[
            if (i > 0) const Divider(height: 10),
            _QuoteLineRow(item: quote.lineItems[i]),
          ],
        ],
      ],
    );

    if (!initiallyExpanded) {
      return Card(
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            l10n.quoteSectionTitle,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          trailing: Text(
            totalFormatted,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
          ),
          children: [heroAndItems],
        ),
      );
    }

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
                    l10n.quoteSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (quote.scopeSnapshot.trim().isNotEmpty &&
                    !quote.scopeSnapshot.trim().contains(
                      'buildings · Inspection',
                    ))
                  Text(
                    quote.scopeSnapshot.trim(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            heroAndItems,
          ],
        ),
      ),
    );
  }
}

class _SignedContractCard extends StatelessWidget {
  const _SignedContractCard({
    required this.request,
    required this.busy,
    required this.onDownloadContract,
  });

  final ServiceRequest request;
  final bool busy;
  final VoidCallback onDownloadContract;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasFile =
        request.contractFileName != null &&
        request.contractFileName!.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const GlassContractIcon(size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.signedContractTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: l10n.contractLegalBasisButton,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l10n.contractLegalBasisButton),
                      content: Text(l10n.contractLegalBasisText),
                      actions: [
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(l10n.close),
                        ),
                      ],
                    ),
                  ),
                  icon: const Icon(Icons.info_outline_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (hasFile) ...[
              Text(
                '${request.contractFileName} · ${formatBytes(request.contractSizeBytes)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: busy ? null : onDownloadContract,
                icon: const Icon(Icons.download_rounded),
                label: Text(l10n.downloadContract),
              ),
            ] else
              Text(
                l10n.contractNotUploadedYet,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class _OccurrencesSectionCard extends StatelessWidget {
  const _OccurrencesSectionCard({
    required this.request,
    required this.onOpenInspection,
  });

  final ServiceRequest request;
  final void Function(ServiceRequestOccurrence occ, String occPay)
  onOpenInspection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeOccurrences = request.occurrences
        .where((o) => o.status.toUpperCase() != 'CANCELLED')
        .toList();
    final unassignedCount = activeOccurrences
        .where((o) => o.status.toUpperCase() == 'PENDING_ASSIGNMENT')
        .length;
    final paymentDueCount = activeOccurrences
        .where((o) => (o.paymentStatus ?? '').toUpperCase() == 'PAYMENT_DUE')
        .length;
    final assignedWithInspectionCount = activeOccurrences
        .where((o) => o.inspectionId != null)
        .length;

    final guidanceText = activeOccurrences.isEmpty
        ? l10n.scheduleAllCancelledGuidance
        : paymentDueCount > 0
        ? l10n.schedulePaymentDueGuidance
        : unassignedCount > 0 && assignedWithInspectionCount == 0
        ? l10n.scheduleAwaitingCrewGuidance
        : unassignedCount > 0
        ? l10n.schedulePartialDispatchGuidance
        : l10n.scheduleCrewAssignedGuidance;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const GlassScheduleIcon(size: 19),
                const SizedBox(width: 8),
                Text(
                  l10n.occurrencesTitle,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(guidanceText, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 10),
            for (var i = 0; i < request.occurrences.length; i++)
              Builder(
                builder: (context) {
                  final occ = request.occurrences[i];
                  final occStatus = occ.status.toUpperCase();
                  final isCancelled = occStatus == 'CANCELLED';
                  final isAssigned = occStatus == 'ASSIGNED';
                  final occPay = (occ.paymentStatus ?? '').toUpperCase();
                  final occLabel = isCancelled
                      ? l10n.occurrenceStatusCancelled
                      : isAssigned
                      ? l10n.occurrenceStatusAssigned
                      : l10n.pendingAssignment;

                  return Column(
                    children: [
                      if (i > 0) const Divider(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    occ.assetName != null &&
                                            occ.assetName!.isNotEmpty
                                        ? '${l10n.occurrenceNumber(occ.occurrenceIndex)} · ${occ.assetCode != null ? '${occ.assetCode} ' : ''}${occ.assetName}'
                                        : l10n.occurrenceNumber(
                                            occ.occurrenceIndex,
                                          ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${formatDateTimeShort(occ.plannedStartAt)} · ${occ.totalPrice != null ? formatVnd(occ.totalPrice) : l10n.pendingAssignment}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      StatusPill(
                                        label: occLabel,
                                        tone: statusToneForCode(occStatus),
                                      ),
                                      if (occPay == 'PAID' ||
                                          occPay == 'PAYMENT_DUE')
                                        StatusPill(
                                          label: localizedPaymentStatus(
                                            l10n,
                                            occPay,
                                          ),
                                          tone: statusToneForCode(occPay),
                                        ),
                                      if (occ.reportAcceptedAt != null)
                                        StatusPill(
                                          label: l10n.reportAcceptedPill,
                                          tone: StatusTone.success,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (!isCancelled && occ.inspectionId != null)
                              FilledButton.tonal(
                                key: Key(
                                  'open-occurrence-inspection-${occ.id}',
                                ),
                                onPressed: () => onOpenInspection(occ, occPay),
                                child: Text(l10n.openInspection),
                              ),
                          ],
                        ),
                      ),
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

class _RequestStageStrip extends StatelessWidget {
  const _RequestStageStrip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    if (status == 'CANCELLED') {
      final (bg, fg) = statusColorsForTone(context, StatusTone.danger);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: fg.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel_outlined, size: 17, color: fg),
            const SizedBox(width: 8),
            Text(
              localizedServiceRequestStatus(l10n, 'CANCELLED'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: fg, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    const stages = [
      'OPEN',
      'QUOTED',
      'ACCEPTED',
      'CONTRACT_SIGNED',
      'ASSIGNED',
    ];
    final activeIdx = stages.indexOf(status);

    String shortLabelFor(String code) => switch (code) {
      'CONTRACT_SIGNED' => l10n.stepContractShort,
      _ => localizedServiceRequestStatus(l10n, code),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < stages.length; i++)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 22,
                  child: Row(
                    children: [
                      Expanded(
                        child: i == 0
                            ? const SizedBox.shrink()
                            : Container(
                                height: 2,
                                color: i <= activeIdx
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                              ),
                      ),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: i <= activeIdx
                              ? scheme.primary
                              : scheme.surfaceContainerLow,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i <= activeIdx
                                ? scheme.primary
                                : scheme.outlineVariant,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          i < activeIdx ? Icons.check_rounded : Icons.circle,
                          size: i < activeIdx ? 13 : 6,
                          color: i <= activeIdx ? Colors.white : scheme.outline,
                        ),
                      ),
                      Expanded(
                        child: i == stages.length - 1
                            ? const SizedBox.shrink()
                            : Container(
                                height: 2,
                                color: i < activeIdx
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  shortLabelFor(stages[i]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: i == activeIdx
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: i <= activeIdx
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ContractDepositMobileCard extends StatelessWidget {
  const _ContractDepositMobileCard({
    required this.request,
    required this.busy,
    required this.onPaySepay,
    required this.onPayVnpay,
    required this.onCancelOrder,
    required this.onPreviewReceipt,
    required this.onDownloadReceipt,
  });

  final ServiceRequest request;
  final bool busy;
  final VoidCallback onPaySepay;
  final VoidCallback onPayVnpay;
  final VoidCallback onCancelOrder;
  final VoidCallback? onPreviewReceipt;
  final VoidCallback onDownloadReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPaid = request.depositStatus == 'PAID';
    final rate = request.resolveDepositRate();
    final rateLabel = rate == rate.roundToDouble()
        ? rate.toInt().toString()
        : rate.toStringAsFixed(2);
    final depositAmount = request.computeDepositAmount();
    final method = (request.depositMethod ?? '').toUpperCase();
    final methodText = switch (method) {
      'SEPAY' => 'Sepay (VietQR)',
      'VNPAY' => 'VNPay',
      _ => request.depositMethod ?? '—',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const GlassPaymentIcon(size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.depositSectionTitle(rateLabel),
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusPill(
                  label: isPaid
                      ? l10n.depositPaidStatus
                      : l10n.depositRequiredStatus,
                  tone: isPaid ? StatusTone.success : StatusTone.warning,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              formatVnd(depositAmount),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            if (isPaid) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.depositPaidBanner,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Text('${l10n.depositMethodLabel}: $methodText'),
              if (request.depositReference != null &&
                  request.depositReference!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${l10n.depositReceiptNumberLabel}: ${request.depositReference}',
                  ),
                ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onPreviewReceipt != null)
                    OutlinedButton.icon(
                      key: const Key('preview-deposit-receipt-btn'),
                      onPressed: busy ? null : onPreviewReceipt,
                      icon: const Icon(Icons.visibility_outlined),
                      label: Text(l10n.viewReceiptAction),
                    ),
                  OutlinedButton.icon(
                    key: const Key('download-deposit-receipt-btn'),
                    onPressed: busy ? null : onDownloadReceipt,
                    icon: const GlassReportIcon(size: 18),
                    label: Text(l10n.downloadDepositReceipt),
                  ),
                ],
              ),
            ] else ...[
              Text(
                l10n.depositNonRefundableNotice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('deposit-pay-sepay-btn'),
                  onPressed: busy ? null : onPaySepay,
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: Text(l10n.payWithSepay),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('deposit-pay-vnpay-btn'),
                  onPressed: busy ? null : onPayVnpay,
                  icon: const GlassPaymentIcon(size: 18),
                  label: Text(l10n.payWithVnpay),
                ),
              ),
              if (request.depositOrderCode != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: busy ? null : onCancelOrder,
                  child: Text(l10n.cancelPendingDepositOrder),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _QuoteLineRow extends StatelessWidget {
  const _QuoteLineRow({required this.item});

  final QuoteLineItem item;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = Theme.of(context).textTheme.bodySmall;
    final hasNonZeroMinimums =
        (item.minPhotos ?? 0) > 0 || (item.minVideos ?? 0) > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.formatDisplayLabel(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (hasNonZeroMinimums)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      context.l10n.quoteMediaMinimums(
                        item.minPhotos ?? 0,
                        item.minVideos ?? 0,
                      ),
                      style: bodyStyle,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatVnd(item.resolvedTotal),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
