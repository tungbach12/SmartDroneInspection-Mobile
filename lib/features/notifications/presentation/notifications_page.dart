import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_drone_inspection/core/localization/app_localizations_context.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/core/utils/formatters.dart';
import 'package:smart_drone_inspection/features/auth/presentation/auth_error_helper.dart';
import 'package:smart_drone_inspection/features/auth/presentation/providers/session_provider.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/service_request.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/providers/contract_providers.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection_chat.dart';
import 'package:smart_drone_inspection/features/notifications/domain/models/app_notification.dart';
import 'package:smart_drone_inspection/features/notifications/presentation/providers/notification_providers.dart';
import 'package:smart_drone_inspection/shared/widgets/app_back_button.dart';
import 'package:smart_drone_inspection/shared/widgets/async_value_widget.dart';
import 'package:smart_drone_inspection/shared/widgets/common_widgets.dart';
import 'package:smart_drone_inspection/shared/widgets/gradient_glass_icons.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final _search = TextEditingController();
  bool _unreadOnly = false;
  bool _busy = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _markAllRead() async {
    setState(() => _busy = true);
    final res = await ref.read(notificationsProvider.notifier).markAllAsRead();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (res) {
      case ApiSuccess():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.allNotificationsMarkedRead)),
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
    final notifsAsync = ref.watch(notificationsProvider);
    final notifNotifier = ref.read(notificationsProvider.notifier);
    final requests =
        ref.watch(serviceRequestsProvider).value ?? const <ServiceRequest>[];
    final inspectionThreads =
        ref.watch(inspectionChatThreadsProvider).value ??
        const <InspectionChatThread>[];
    final currentUserId = ref.watch(authNotifierProvider).value?.user?.id;
    final chatUnreadRequests = requests
        .where((r) => r.unreadCountForUser(currentUserId) > 0)
        .toList();
    final chatUnreadInspections = inspectionThreads
        .where(
          (t) =>
              t.inspectionId != null && t.unreadCountForUser(currentUserId) > 0,
        )
        .toList();
    final hasAnyUnreadNotif = (notifsAsync.value ?? const <AppNotification>[])
        .any((n) => !n.read);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/home'),
        title: Text(l10n.notificationsTitle),
        actions: [
          if (hasAnyUnreadNotif)
            TextButton.icon(
              key: const Key('mark-all-read-btn'),
              onPressed: _busy ? null : _markAllRead,
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: Text(l10n.markAllReadAction),
            ),
          FilterChip(
            label: Text(l10n.unreadOnly),
            selected: _unreadOnly,
            onSelected: (v) => setState(() => _unreadOnly = v),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.searchNotificationsHint,
                prefixIcon: const GlassSearchIcon(size: 18),
                suffixIcon: _search.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: AsyncValueWidget<List<AppNotification>>(
              value: notifsAsync,
              onRetry: () => ref.read(notificationsProvider.notifier).refresh(),
              builder: (items) {
                final q = _search.text.trim().toLowerCase();
                final visible = items.where((n) {
                  if (_unreadOnly && n.read) return false;
                  if (q.isEmpty) return true;
                  return n.title.toLowerCase().contains(q) ||
                      n.body.toLowerCase().contains(q);
                }).toList();

                if (visible.isEmpty &&
                    chatUnreadRequests.isEmpty &&
                    chatUnreadInspections.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(notificationsProvider.notifier).refresh(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 80),
                        EmptyState(
                          icon: Icons.notifications_none_rounded,
                          title: l10n.noNotificationsYet,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(notificationsProvider.notifier).refresh(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (chatUnreadRequests.isNotEmpty) ...[
                        Text(
                          l10n.unreadChatSection(chatUnreadRequests.length),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        for (final req in chatUnreadRequests) ...[
                          Card(
                            child: ListTile(
                              leading: const GlassIconBadge(
                                size: 38,
                                borderRadius: 11,
                                tone: GlassTone.cyan,
                                child: GlassChatIcon(size: 18),
                              ),
                              title: Text(req.description),
                              trailing: StatusPill(
                                label: l10n.unreadMessagesBadge(
                                  req.unreadCountForUser(currentUserId),
                                ),
                                tone: StatusTone.warning,
                              ),
                              onTap: () =>
                                  context.push('/requests/${req.id}/chat'),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                      ],
                      if (chatUnreadInspections.isNotEmpty) ...[
                        Text(
                          l10n.unreadInspectionChatSection(
                            chatUnreadInspections.length,
                          ),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        for (final thread in chatUnreadInspections) ...[
                          Card(
                            child: ListTile(
                              leading: const GlassIconBadge(
                                size: 38,
                                borderRadius: 11,
                                tone: GlassTone.cyan,
                                child: GlassChatIcon(size: 18),
                              ),
                              title: Text(
                                thread.assetName ??
                                    thread.counterpartName ??
                                    l10n.inspectionChatTitle,
                              ),
                              trailing: StatusPill(
                                label: l10n.unreadMessagesBadge(
                                  thread.unreadCountForUser(currentUserId),
                                ),
                                tone: StatusTone.warning,
                              ),
                              onTap: () async {
                                await context.push(
                                  '/inspections/${thread.inspectionId}/chat',
                                );
                                if (mounted) {
                                  ref.invalidate(inspectionChatThreadsProvider);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                      ],
                      for (final item in visible) ...[
                        Card(
                          child: ListTile(
                            leading: _NotificationGlassLeading(item: item),
                            title: Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: item.read
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (item.body.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(item.body),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  formatDateTimeShort(item.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            onTap: () async {
                              if (!item.read) {
                                await ref
                                    .read(notificationsProvider.notifier)
                                    .markAsRead(item.id);
                              }
                              if (!context.mounted) return;
                              final route = resolveMobileNotificationRoute(
                                item.targetPath,
                              );
                              if (route != null) {
                                context.push(route);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (notifNotifier.hasMore) ...[
                        const SizedBox(height: 4),
                        Center(
                          child: OutlinedButton(
                            onPressed: notifNotifier.loadingMore
                                ? null
                                : () => notifNotifier.loadMore(),
                            child: Text(l10n.loadMore),
                          ),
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

class _NotificationGlassLeading extends StatelessWidget {
  const _NotificationGlassLeading({required this.item});

  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final event = item.eventType.toUpperCase();
    final path = (item.targetPath ?? '').toLowerCase();
    final (
      kind,
      tone,
    ) = event.contains('CONTRACT') || path.contains('/requests')
        ? (GlassIconKind.contract, GlassTone.cyan)
        : event.contains('CHAT') ||
              event.contains('MESSAGE') ||
              path.contains('chat')
        ? (GlassIconKind.chat, GlassTone.cyan)
        : event.contains('PAY') ||
              event.contains('DEPOSIT') ||
              path.contains('settlement')
        ? (GlassIconKind.payment, GlassTone.emerald)
        : event.contains('REPORT') || path.contains('report')
        ? (GlassIconKind.report, GlassTone.blue)
        : event.contains('ABORT') ||
              event.contains('CANCEL') ||
              event.contains('REJECT')
        ? (GlassIconKind.warning, GlassTone.amber)
        : event.contains('INSPECTION') || path.contains('/inspections')
        ? (GlassIconKind.inspection, GlassTone.indigo)
        : (GlassIconKind.bell, GlassTone.amber);

    return GlassIconBadge(
      size: 38,
      borderRadius: 11,
      tone: tone,
      muted: item.read,
      child: GlassSvgIcon(kind, size: 18, tone: tone, muted: item.read),
    );
  }
}
