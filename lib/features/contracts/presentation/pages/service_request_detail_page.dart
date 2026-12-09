import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_drone_inspection/core/localization/app_localizations_context.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/core/utils/formatters.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:smart_drone_inspection/features/auth/presentation/auth_error_helper.dart';
import 'package:smart_drone_inspection/features/auth/presentation/providers/session_provider.dart';
import 'package:smart_drone_inspection/features/contracts/data/contract_repository.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/service_request.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/providers/contract_providers.dart';
import 'package:smart_drone_inspection/features/inspections/presentation/widgets/sepay_qr_dialog.dart';
import 'package:smart_drone_inspection/shared/widgets/async_value_widget.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestDetailsTitle)),
      body: AsyncValueWidget<ServiceRequest>(
        value: reqAsync,
        onRetry: () =>
            ref.invalidate(serviceRequestDetailProvider(widget.requestId)),
        builder: (req) {
          final asset = assetById[req.assetId];
          final effectiveStatus = req.effectiveStatus;
          final unreadCount = req.unreadCountForUser(currentUserId);

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(serviceRequestDetailProvider(widget.requestId));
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
                              child: Text(
                                asset != null
                                    ? '${asset.name} (${asset.code})'
                                    : '#${req.id.substring(0, 8)}',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            StatusPill(
                              label: localizedServiceRequestStatus(
                                l10n,
                                effectiveStatus,
                              ),
                              tone: statusToneForCode(effectiveStatus),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (req.description.isNotEmpty) Text(req.description),
                        const SizedBox(height: 10),
                        Text(
                          '${formatDateShort(req.requestedFrom)} · ${req.windowStart}–${req.windowEnd} (${req.timezone})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        _RequestStageStrip(status: effectiveStatus),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Quote Section
                Card(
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
                        const SizedBox(height: 10),
                        if (req.currentQuote == null)
                          Text(
                            l10n.noQuoteYet,
                            style: Theme.of(context).textTheme.bodySmall,
                          )
                        else ...[
                          Text(
                            req.currentQuote!.scopeSnapshot,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${l10n.firstWindowLabel}: ${formatDateTimeShort(req.currentQuote!.firstOccurrenceStartAt)} → ${formatDateTimeShort(req.currentQuote!.firstOccurrenceEndAt)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (req.requestAssets.length > 1 &&
                              (req.currentQuote!.perAssetPricing ||
                                  req.currentQuote!.assetBreakdowns.length >
                                      1)) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.quoteCycleTotalLabel(
                                      req.requestAssets.length,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Text(
                                  formatVnd(
                                    req.currentQuote!.resolveCycleTotalVnd(
                                      req.requestAssets.length,
                                    ),
                                  ),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                ),
                              ],
                            ),
                            if (req.requestType == 'RECURRING' &&
                                (req.occurrenceCount ?? 1) > 1) ...[
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.quoteTotalContractLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  Text(
                                    formatVnd(req.computeContractTotalVnd()),
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              l10n.quoteBreakdownByBuilding,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            for (final breakdown
                                in req.currentQuote!.assetBreakdowns)
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ExpansionTile(
                                  dense: true,
                                  tilePadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 2,
                                  ),
                                  childrenPadding: const EdgeInsets.fromLTRB(
                                    12,
                                    0,
                                    12,
                                    10,
                                  ),
                                  shape: const Border(),
                                  collapsedShape: const Border(),
                                  title: Text(
                                    breakdown.assetCode != null
                                        ? '${breakdown.assetCode} · ${breakdown.assetName ?? ''}'
                                              .trim()
                                        : (breakdown.assetName ??
                                              breakdown.assetId),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: Text(
                                    breakdown.sharedAllocatedVnd > 0
                                        ? '${l10n.quoteItemsCount(breakdown.itemCount)} · +${formatVnd(breakdown.sharedAllocatedVnd)} ${l10n.quoteAllocatedSharedFee}'
                                        : l10n.quoteItemsCount(
                                            breakdown.itemCount,
                                          ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  trailing: Text(
                                    formatVnd(breakdown.totalVnd),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  children: [
                                    for (final item
                                        in req.currentQuote!.lineItems.where(
                                          (li) =>
                                              li.assetId == breakdown.assetId,
                                        ))
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.formatDisplayLabel(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                            ),
                                            Text(
                                              formatVnd(item.resolvedTotal),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (breakdown.sharedAllocatedVnd > 0) ...[
                                      const Divider(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            l10n.quoteAllocatedSharedFee,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                          Text(
                                            '+${formatVnd(breakdown.sharedAllocatedVnd)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            if (req.currentQuote!.lineItems.any(
                              (li) => li.assetId == null,
                            )) ...[
                              const SizedBox(height: 4),
                              Text(
                                l10n.quoteSharedFeeLabel,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              for (final item
                                  in req.currentQuote!.lineItems.where(
                                    (li) => li.assetId == null,
                                  ))
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.formatDisplayLabel(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                      Text(
                                        formatVnd(item.resolvedTotal),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ] else ...[
                            if (req.requestAssets.length > 1) ...[
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: req.requestAssets
                                    .map(
                                      (b) => Chip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(
                                          b.assetCode != null
                                              ? '${b.assetCode} · ${b.assetName ?? ''}'
                                                    .trim()
                                              : (b.assetName ?? b.assetId),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (req.currentQuote!.lineItems.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              for (final item in req.currentQuote!.lineItems)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.formatDisplayLabel(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                      Text(
                                        formatVnd(item.resolvedTotal),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.quoteAmountLabel),
                                Text(
                                  req.currentQuote!.pricePerOccurrenceVnd !=
                                          null
                                      ? formatVnd(
                                          req
                                              .currentQuote!
                                              .pricePerOccurrenceVnd,
                                        )
                                      : '\$${req.currentQuote!.pricePerOccurrenceUsd.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                ),
                              ],
                            ),
                          ],
                          if (effectiveStatus == 'QUOTED') ...[
                            const SizedBox(height: 8),
                            Builder(
                              builder: (context) {
                                final rate = req.resolveDepositRate(
                                  fallbackRate: policyDepositRate,
                                );
                                final previewDeposit = req.computeDepositAmount(
                                  fallbackRate: policyDepositRate,
                                );
                                if (rate <= 0 || previewDeposit <= 0) {
                                  return const SizedBox.shrink();
                                }
                                final rateStr = rate == rate.roundToDouble()
                                    ? rate.toInt().toString()
                                    : rate.toStringAsFixed(2);
                                return Text(
                                  l10n.depositPolicyQuoteLine(
                                    rateStr,
                                    formatVnd(previewDeposit),
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall,
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                key: const Key('accept-quote-btn'),
                                onPressed: _busy
                                    ? null
                                    : () => _acceptQuote(req),
                                icon: const Icon(Icons.check_circle_outline),
                                label: Text(l10n.acceptQuote),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Order Chat Card
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.chat_outlined),
                    title: Text(l10n.orderChatTitle),
                    subtitle: Text('${req.messages.length} messages'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (unreadCount > 0)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: StatusPill(
                              label: l10n.unreadMessagesBadge(unreadCount),
                              tone: StatusTone.warning,
                            ),
                          ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: () => context.push('/requests/${req.id}/chat'),
                  ),
                ),
                const SizedBox(height: 12),

                // Signed Contract Card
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
                                l10n.signedContractTitle,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            TextButton(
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
                              child: Text(l10n.contractLegalBasisButton),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (req.contractFileName != null &&
                            req.contractFileName!.isNotEmpty) ...[
                          Text(
                            '${req.contractFileName} · ${formatBytes(req.contractSizeBytes)}',
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () => _downloadSignedContract(req),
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
                ),

                if (req.contractFileName != null &&
                    req.contractFileName!.isNotEmpty &&
                    req.depositStatus != null) ...[
                  const SizedBox(height: 12),
                  _ContractDepositMobileCard(
                    request: req,
                    busy: _busy,
                    onPaySepay: () => _payDepositWithSepay(req),
                    onPayVnpay: () => _payDepositWithVnpay(req),
                    onCancelOrder: () => _cancelPendingDeposit(req),
                    onPreviewReceipt: _isImageReceipt(req)
                        ? () => _previewDepositReceipt(req)
                        : null,
                    onDownloadReceipt: () => _downloadDepositReceipt(req),
                  ),
                ],

                if (req.occurrences.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Builder(
                    builder: (context) {
                      final activeOccurrences = req.occurrences
                          .where((o) => o.status.toUpperCase() != 'CANCELLED')
                          .toList();
                      final unassignedCount = activeOccurrences
                          .where(
                            (o) =>
                                o.status.toUpperCase() == 'PENDING_ASSIGNMENT',
                          )
                          .length;
                      final paymentDueCount = activeOccurrences
                          .where(
                            (o) =>
                                (o.paymentStatus ?? '').toUpperCase() ==
                                'PAYMENT_DUE',
                          )
                          .length;
                      final assignedWithInspectionCount = activeOccurrences
                          .where((o) => o.inspectionId != null)
                          .length;

                      final guidanceText = activeOccurrences.isEmpty
                          ? l10n.scheduleAllCancelledGuidance
                          : paymentDueCount > 0
                          ? l10n.schedulePaymentDueGuidance
                          : unassignedCount > 0 &&
                                assignedWithInspectionCount == 0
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
                              Text(
                                l10n.occurrencesTitle,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                guidanceText,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              for (final occ in req.occurrences)
                                Builder(
                                  builder: (context) {
                                    final occStatus = occ.status.toUpperCase();
                                    final isCancelled =
                                        occStatus == 'CANCELLED';
                                    final isAssigned = occStatus == 'ASSIGNED';
                                    final occPay = (occ.paymentStatus ?? '')
                                        .toUpperCase();
                                    final occLabel = isCancelled
                                        ? l10n.occurrenceStatusCancelled
                                        : isAssigned
                                        ? l10n.occurrenceStatusAssigned
                                        : l10n.pendingAssignment;

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  occ.assetName != null &&
                                                          occ
                                                              .assetName!
                                                              .isNotEmpty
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
                                                      tone: statusToneForCode(
                                                        occStatus,
                                                      ),
                                                    ),
                                                    if (occPay == 'PAID' ||
                                                        occPay == 'PAYMENT_DUE')
                                                      StatusPill(
                                                        label:
                                                            localizedPaymentStatus(
                                                              l10n,
                                                              occPay,
                                                            ),
                                                        tone: statusToneForCode(
                                                          occPay,
                                                        ),
                                                      ),
                                                    if (occ.reportAcceptedAt !=
                                                        null)
                                                      StatusPill(
                                                        label: l10n
                                                            .reportAcceptedPill,
                                                        tone:
                                                            StatusTone.success,
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (!isCancelled &&
                                              occ.inspectionId != null)
                                            FilledButton.tonal(
                                              key: Key(
                                                'open-occurrence-inspection-${occ.id}',
                                              ),
                                              onPressed: () => context.push(
                                                occ.reportAcceptedAt != null ||
                                                        occPay == 'PAID'
                                                    ? '/inspections/${occ.inspectionId}?tab=1'
                                                    : '/inspections/${occ.inspectionId}',
                                              ),
                                              child: Text(l10n.openInspection),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          );
        },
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
    const stages = [
      'OPEN',
      'QUOTED',
      'ACCEPTED',
      'CONTRACT_SIGNED',
      'ASSIGNED',
    ];
    final activeIdx = stages.indexOf(status);

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < stages.length; i++)
          StatusPill(
            label: localizedServiceRequestStatus(l10n, stages[i]),
            tone: status == 'CANCELLED'
                ? StatusTone.danger
                : (i <= activeIdx ? StatusTone.primary : StatusTone.neutral),
            icon: i <= activeIdx && status != 'CANCELLED'
                ? Icons.check_rounded
                : null,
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
                    icon: const Icon(Icons.receipt_long_rounded),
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
                  icon: const Icon(Icons.payment_rounded),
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
