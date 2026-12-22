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
import 'package:smart_drone_inspection/shared/widgets/app_back_button.dart';
import 'package:smart_drone_inspection/shared/widgets/async_value_widget.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';
import 'package:smart_drone_inspection/shared/widgets/gradient_glass_icons.dart';

class FinanceHistoryPage extends ConsumerStatefulWidget {
  const FinanceHistoryPage({super.key});

  @override
  ConsumerState<FinanceHistoryPage> createState() => _FinanceHistoryPageState();
}

class _FinanceHistoryPageState extends ConsumerState<FinanceHistoryPage> {
  int _page = 0;
  bool _busy = false;
  String _statusFilter = 'ALL';
  String _methodFilter = 'ALL';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    String statusLabel(String code) => switch (code) {
      'REFUND_REQUESTED' => vi ? 'Chờ duyệt hoàn' : 'Refund requested',
      'REFUND_APPROVED' => vi ? 'Chờ chuyển tiền' : 'Refund approved',
      'REFUNDED' => vi ? 'Đã hoàn tiền' : 'Refunded',
      'PARTIALLY_REFUNDED' =>
        vi ? 'Đã hoàn một phần (cũ)' : 'Partial refund (legacy)',
      'OVERDUE' => vi ? 'Quá hạn' : 'Overdue',
      _ => localizedPaymentStatus(l10n, code),
    };
    final hasFilter =
        _statusFilter != 'ALL' ||
        _methodFilter != 'ALL' ||
        _searchCtrl.text.trim().isNotEmpty;
    final queryKey = (
      page: _page,
      status: _statusFilter,
      method: _methodFilter,
      search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
    );
    final historyAsync = hasFilter
        ? ref.watch(customerFinanceHistoryFilteredProvider(queryKey))
        : ref.watch(customerFinanceHistoryProvider(_page));
    void invalidateActive() {
      if (hasFilter) {
        ref.invalidate(customerFinanceHistoryFilteredProvider(queryKey));
      } else {
        ref.invalidate(customerFinanceHistoryProvider(_page));
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/profile'),
        title: Text(l10n.financeHistoryTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const GlassSearchIcon(size: 18),
                    isDense: true,
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _page = 0);
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() => _page = 0),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final opt in [
                        ('ALL', l10n.filterAll),
                        for (final code in [
                          'PAID',
                          'PAYMENT_DUE',
                          'OVERDUE',
                          'REFUND_REQUESTED',
                          'REFUND_APPROVED',
                          'REFUNDED',
                        ])
                          (code, statusLabel(code)),
                      ]) ...[
                        FilterChip(
                          selected: _statusFilter == opt.$1,
                          label: Text(opt.$2),
                          onSelected: (_) => setState(() {
                            _statusFilter = opt.$1;
                            _page = 0;
                          }),
                        ),
                        const SizedBox(width: 6),
                      ],
                      for (final m in ['SEPAY', 'VNPAY']) ...[
                        FilterChip(
                          selected: _methodFilter == m,
                          label: Text(m),
                          onSelected: (sel) => setState(() {
                            _methodFilter = sel ? m : 'ALL';
                            _page = 0;
                          }),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncValueWidget<CustomerFinanceHistoryPage>(
              value: historyAsync,
              onRetry: invalidateActive,
              builder: (data) {
                final deposits = data.contractDeposits;
                final pending = data.pendingItems;
                final items = data.content;
                if (deposits.isEmpty && pending.isEmpty && items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => invalidateActive(),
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
                  onRefresh: () async => invalidateActive(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (pending.isNotEmpty) ...[
                        Text(
                          'Pending / Due (${pending.length})',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        for (final p in pending) ...[
                          Card(
                            child: ListTile(
                              title: Text(
                                '${p.assetName ?? l10n.occurrenceNumber(p.occurrenceIndex)} · #${p.occurrenceIndex}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatVnd(p.amount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  StatusPill(
                                    label: localizedPaymentStatus(
                                      l10n,
                                      p.status,
                                    ),
                                    tone: statusToneForCode(p.status),
                                  ),
                                ],
                              ),
                              onTap: () =>
                                  context.push('/requests/${p.requestId}'),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (deposits.isNotEmpty) ...[
                        Text(
                          l10n.contractDepositsSection,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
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
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        formatVnd(dep.amount),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                      ),
                                    ],
                                  ),
                                  if (dep.requestDescription != null &&
                                      dep.requestDescription!
                                          .trim()
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      dep.requestDescription!.trim(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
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
                                                dep.depositRate!
                                                    .toStringAsFixed(0),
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                  if (dep.confirmedAt != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      formatDateTimeShort(dep.confirmedAt),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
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
                                            : () =>
                                                  _downloadDepositReceipt(dep),
                                        icon: const Icon(
                                          Icons.receipt_long_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          l10n.downloadDepositReceipt,
                                        ),
                                      ),
                                      FilledButton.tonal(
                                        onPressed: () => context.push(
                                          '/requests/${dep.requestId}',
                                        ),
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
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        for (final row in items) ...[
                          Card(
                            child: ListTile(
                              title: Text(
                                '${row.assetName ?? l10n.occurrenceNumber(row.occurrenceIndex)} · #${row.occurrenceIndex}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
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
                                  TextButton(
                                    onPressed: () async {
                                      final changed = await showDialog<bool>(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (_) => _RefundDetails(
                                          row: row,
                                          repository: ref.read(
                                            contractRepositoryProvider,
                                          ),
                                        ),
                                      );
                                      if (changed == true && mounted) {
                                        invalidateActive();
                                      }
                                    },
                                    child: Text(
                                      Localizations.localeOf(context)
                                                  .languageCode ==
                                              'vi'
                                          ? 'Lịch sử và hoàn tiền'
                                          : 'History and refunds',
                                    ),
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
                                    label: statusLabel(row.status),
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
          ),
        ],
      ),
    );
  }
}

class _RefundDetails extends StatefulWidget {
  const _RefundDetails({required this.row, required this.repository});
  final CustomerFinanceHistoryItem row;
  final ContractRepository repository;
  @override
  State<_RefundDetails> createState() => _RefundDetailsState();
}

class _RefundDetailsState extends State<_RefundDetails> {
  late final review = widget.repository.refundReview(
    widget.row.requestId,
    widget.row.occurrenceId,
  );
  late final timeline = widget.repository.financeTimeline(
    widget.row.occurrenceId,
  );
  final reason = TextEditingController();
  PlatformFile? file;
  bool busy = false;
  bool error = false;
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || reason.text.trim().isEmpty) return;
    setState(() {
      busy = true;
      error = false;
    });
    try {
      await widget.repository.requestFullRefund(
        widget.row.requestId,
        widget.row.occurrenceId,
        reason.text,
        await file?.readAsBytes(),
        file?.name,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    final labels = vi
        ? {
            'REQUESTED': 'Chờ duyệt',
            'APPROVED': 'Đã duyệt, chờ chuyển tiền',
            'REJECTED': 'Đã từ chối',
            'REFUNDED': 'Đã hoàn tiền',
            'DEPOSIT_ALLOCATED': 'Cọc phân bổ',
            'PAYMENT_DUE': 'Cần thanh toán',
            'PAYMENT_SETTLED': 'Đã thanh toán',
            'ORDER_OPENED': 'Tạo lệnh',
            'ORDER_CANCELLED': 'Hủy lệnh',
          }
        : <String, String>{};
    final failed = Text(
      vi ? 'Không thể tải lịch sử.' : 'Unable to load history.',
    );
    return AlertDialog(
      title: Text(vi ? 'Giao dịch và hoàn tiền' : 'Transactions and refunds'),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder(
            future: timeline,
            builder: (context, snapshot) {
              if (snapshot.hasError) return failed;
              final data = snapshot.data;
              if (data == null) return const LinearProgressIndicator();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in data['entries'] as List)
                    if ([
                      'DEPOSIT_ALLOCATED',
                      'PAYMENT_SETTLED',
                    ].contains(e['kind']))
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(
                          labels[e['kind']] ??
                              (e['kind'] == 'PAYMENT_SETTLED'
                                  ? 'Balance paid'
                                  : 'Deposit allocated'),
                        ),
                        subtitle: Text(formatVnd(e['amount'])),
                        children: [
                          Text(formatDateTimeShort(e['at'])),
                          if (e['reference'] != null) Text(e['reference']),
                          if (e['kind'] == 'PAYMENT_SETTLED' &&
                              data['dueAt'] != null)
                            Text(
                              [
                                vi ? 'Hạn trả' : 'Due',
                                formatDateTimeShort(data['dueAt']),
                                if ((data['lateDays'] ?? 0) > 0) ...[
                                  data['lateDays'],
                                  vi ? 'ngày trễ' : 'days late',
                                ],
                              ].join(' '),
                            ),
                        ],
                      ),
                  for (final e in data['entries'] as List)
                    if (e['kind'] == 'REFUNDED' && e['refundId'] is String)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(vi ? 'Đã hoàn tiền' : 'Refunded'),
                        subtitle: Text(formatVnd(e['amount'])),
                        children: [
                          Text(formatDateTimeShort(e['at'])),
                          if (e['reference'] != null) Text(e['reference']),
                          TextButton(
                            onPressed: () async {
                              try {
                                final id = e['refundId'] as String;
                                final bytes = await widget.repository
                                    .refundReceipt(widget.row.occurrenceId, id);
                                if (!mounted) return;
                                await FilePicker.saveFile(
                                  fileName: 'refund-$id.pdf',
                                  bytes: bytes,
                                );
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        vi
                                            ? 'Không tải được biên lai.'
                                            : 'Could not download receipt.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            child: Text(
                              vi
                                  ? 'Tải biên lai hoàn tiền'
                                  : 'Download refund receipt',
                            ),
                          ),
                        ],
                      ),
                  for (final p in data['proofs'] as List)
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        vi ? 'Chứng từ chuyển khoản' : 'Transfer proof',
                      ),
                      children: [
                        Text(
                          [
                            formatDateTimeShort(p['transferredAt']),
                            p['reference'],
                            p['bank'],
                            p['maskedAccount'],
                          ].join(' · '),
                        ),
                        TextButton(
                          onPressed: () async {
                            try {
                              final (bytes, name) = await widget.repository
                                  .transferReceipt(
                                    widget.row.occurrenceId,
                                    p['id'],
                                  );
                              if (!mounted) return;
                              await FilePicker.saveFile(
                                fileName: name,
                                bytes: bytes,
                              );
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      vi
                                          ? 'Không tải được biên lai.'
                                          : 'Could not download receipt.',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          child: Text(vi ? 'Tải chứng từ' : 'Download proof'),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
          const Divider(),
          FutureBuilder(
            future: review,
            builder: (context, snapshot) {
              if (snapshot.hasError) return failed;
              final data = snapshot.data;
              if (data == null) return const LinearProgressIndicator();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data['eligible'] == true)
                    Text(
                      [
                        vi ? 'Hoàn toàn bộ' : 'Full refund',
                        formatVnd(data['amount']),
                      ].join(' · '),
                    ),
                  if (data['eligible'] == true && data['deadline'] != null)
                    Text(
                      [
                        vi ? 'Hạn yêu cầu' : 'Request by',
                        formatDateTimeShort(data['deadline']),
                      ].join(' '),
                    ),
                  for (final h in data['history'] as List)
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        labels[h['status']] ??
                            const {
                              'REQUESTED': 'Refund requested',
                              'APPROVED': 'Approved, transfer pending',
                              'REJECTED': 'Refund declined',
                              'REFUNDED': 'Refunded',
                            }[h['status']] ??
                            'Refund',
                      ),
                      subtitle: Text(formatVnd(h['amount'])),
                      children: [
                        Text(formatDateTimeShort(h['requestedAt'])),
                        for (final text in [
                          h['reason'],
                          h['rejection'],
                          h['transferReference'],
                        ].whereType<String>())
                          Text(text),
                      ],
                    ),
                  if (data['eligible'] == true) ...[
                    TextField(
                      controller: reason,
                      enabled: !busy,
                      maxLength: 2000,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: vi ? 'Lý do hoàn tiền' : 'Refund reason',
                      ),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () async {
                              if (file != null) {
                                setState(() {
                                  file = null;
                                  error = false;
                                });
                                return;
                              }
                              try {
                                final result = await FilePicker.pickFiles();
                                if (mounted && result.isNotEmpty) {
                                  final selected = result.first;
                                  final length = await selected.length();
                                  if (!mounted) return;
                                  setState(() {
                                    error = length > 10485760 || length == 0;
                                    file = error ? null : selected;
                                  });
                                }
                              } catch (_) {
                                if (mounted) {
                                  setState(() => error = true);
                                }
                              }
                            },
                      child: Text(
                        file != null
                            ? [vi ? 'Bỏ tệp' : 'Remove', file?.name].join(' ')
                            : (vi
                                  ? 'Đính kèm bằng chứng (tùy chọn)'
                                  : 'Attach evidence (optional)'),
                      ),
                    ),
                    if (error)
                      Text(
                        vi
                            ? 'Kiểm tra tệp và trạng thái yêu cầu.'
                            : 'Check the file and request status.',
                      ),
                    FilledButton(
                      onPressed: busy || reason.text.trim().isEmpty
                          ? null
                          : submit,
                      child: Text(
                        vi ? 'Yêu cầu hoàn 100%' : 'Request full refund',
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: Text(context.l10n.close),
        ),
      ],
    );
  }
}
