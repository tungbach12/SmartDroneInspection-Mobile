import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_drone_inspection/core/localization/app_localizations_context.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/core/utils/formatters.dart';
import 'package:smart_drone_inspection/features/auth/presentation/auth_error_helper.dart';
import 'package:smart_drone_inspection/features/contracts/data/contract_repository.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/finance_history.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/providers/contract_providers.dart';
import 'package:smart_drone_inspection/shared/widgets/async_value_widget.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';

class FinanceHistoryPage extends ConsumerStatefulWidget {
  const FinanceHistoryPage({super.key});

  @override
  ConsumerState<FinanceHistoryPage> createState() => _FinanceHistoryPageState();
}

class _FinanceHistoryPageState extends ConsumerState<FinanceHistoryPage> {
  int _page = 0;
  bool _busy = false;

  Future<void> _downloadDepositReceipt(CustomerDepositHistoryItem item) async {
    setState(() => _busy = true);
    final res = await ref
        .read(contractRepositoryProvider)
        .downloadDepositReceiptBytes(item.requestId);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (res) {
      case ApiSuccess(:final data):
        final shortId = item.requestId.length > 8
            ? item.requestId.substring(0, 8)
            : item.requestId;
        final fileName =
            item.receiptFileName ?? 'contract-deposit-receipt-$shortId.pdf';
        final lower = fileName.toLowerCase();
        final isImage =
            lower.endsWith('.png') ||
            lower.endsWith('.jpg') ||
            lower.endsWith('.jpeg') ||
            lower.endsWith('.webp');
        if (isImage) {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(fileName),
              content: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(data, fit: BoxFit.contain),
              ),
              actions: [
                TextButton(
                  onPressed: () => FilePicker.saveFile(
                    dialogTitle: fileName,
                    fileName: fileName,
                    bytes: data,
                  ),
                  child: Text(context.l10n.download),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(context.l10n.close),
                ),
              ],
            ),
          );
          return;
        }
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

  String _methodLabel(String? method) {
    final norm = (method ?? '').trim().toUpperCase();
    return switch (norm) {
      'SEPAY' => 'Sepay (VietQR)',
      'VNPAY' => 'VNPay',
      _ => method?.trim().isNotEmpty == true ? method!.trim() : '—',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final historyAsync = ref.watch(customerFinanceHistoryProvider(_page));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.financeHistoryTitle)),
      body: AsyncValueWidget<CustomerFinanceHistoryPage>(
        value: historyAsync,
        onRetry: () => ref.invalidate(customerFinanceHistoryProvider(_page)),
        builder: (data) {
          final deposits = data.contractDeposits;
          final items = data.content;
          if (deposits.isEmpty && items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async =>
                  ref.invalidate(customerFinanceHistoryProvider(_page)),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: l10n.noFinanceHistoryYet,
                  ),
                ],
              ),
            );
          }

          final hasPrev = _page > 0;
          final hasNext = ((_page + 1) * data.size) < data.totalElements;

          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(customerFinanceHistoryProvider(_page)),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (deposits.isNotEmpty) ...[
                  Text(
                    l10n.contractDepositsSection,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final dep in deposits) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    dep.assetName ??
                                        dep.requestDescription ??
                                        dep.requestId,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Text(
                                  formatVnd(dep.amount),
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                ),
                              ],
                            ),
                            if (dep.requestDescription != null &&
                                dep.requestDescription!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                dep.requestDescription!.trim(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                StatusPill(
                                  label: dep.depositRate != null
                                      ? l10n.depositSectionTitle(
                                          dep.depositRate!.toStringAsFixed(0),
                                        )
                                      : l10n.depositPaidStatus,
                                  tone: StatusTone.primary,
                                ),
                                StatusPill(
                                  label: _methodLabel(dep.depositMethod),
                                  tone: StatusTone.success,
                                ),
                              ],
                            ),
                            if (dep.reference != null &&
                                dep.reference!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${l10n.depositReceiptNumberLabel}: ${dep.reference}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            if (dep.confirmedAt != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                formatDateTimeShort(dep.confirmedAt),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _busy
                                      ? null
                                      : () => _downloadDepositReceipt(dep),
                                  icon: const Icon(
                                    Icons.receipt_long_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.downloadDepositReceipt),
                                ),
                                FilledButton.tonal(
                                  onPressed: () =>
                                      context.push('/requests/${dep.requestId}'),
                                  child: Text(l10n.openContractAction),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 12),
                ],
                if (items.isNotEmpty) ...[
                  Text(
                    l10n.flightSettlementsSection,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final row in items) ...[
                    Card(
                      child: ListTile(
                        title: Text(
                          '${row.assetName ?? l10n.occurrenceNumber(row.occurrenceIndex)} · #${row.occurrenceIndex}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (row.requestDescription != null &&
                                row.requestDescription!.trim().isNotEmpty)
                              Text(
                                row.requestDescription!.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            const SizedBox(height: 4),
                            Text(
                              '${_methodLabel(row.paymentMethod)}${row.reference != null ? ' · ${row.reference}' : ''}',
                            ),
                            if (row.confirmedAt != null)
                              Text(formatDateTimeShort(row.confirmedAt)),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formatVnd(row.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusPill(
                              label: localizedPaymentStatus(l10n, row.status),
                              tone: statusToneForCode(row.status),
                            ),
                          ],
                        ),
                        onTap: () =>
                            context.push('/requests/${row.requestId}'),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
                if (hasPrev || hasNext) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (hasPrev)
                        OutlinedButton(
                          onPressed: () => setState(() => _page -= 1),
                          child: const Text('<'),
                        ),
                      if (hasPrev && hasNext) const SizedBox(width: 12),
                      if (hasNext)
                        OutlinedButton(
                          onPressed: () => setState(() => _page += 1),
                          child: Text(l10n.loadMore),
                        ),
                    ],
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
