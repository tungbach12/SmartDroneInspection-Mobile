import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/network/api_failure.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/features/auth/presentation/providers/session_provider.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/providers/contract_providers.dart';
import 'package:smart_drone_inspection/features/inspections/data/inspection_repository.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection_chat.dart';
import 'package:smart_drone_inspection/features/notifications/data/notification_repository.dart';
import 'package:smart_drone_inspection/features/notifications/domain/models/app_notification.dart';

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;

  @override
  Future<List<AppNotification>> build() => _fetchPage(1);

  Future<List<AppNotification>> _fetchPage(int page) async {
    final res = await ref
        .read(notificationRepositoryProvider)
        .listPaged(page: page, pageSize: 20);
    return switch (res) {
      ApiSuccess(:final data) => () {
        _page = data.page;
        _hasMore = data.hasMore;
        return data.items;
      }(),
      ApiError(:final failure) => throw ApiFailureException(failure),
    };
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchPage(1));
    ref.invalidate(serverUnreadNotificationsProvider);
    ref.invalidate(inspectionChatThreadsProvider);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await _fetchPage(_page + 1);
      final current = state.value ?? const <AppNotification>[];
      final existingIds = {for (final n in current) n.id};
      state = AsyncData([
        ...current,
        for (final item in next)
          if (!existingIds.contains(item.id)) item,
      ]);
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> markAsRead(String id) async {
    final res = await ref.read(notificationRepositoryProvider).markAsRead(id);
    if (res is ApiSuccess<AppNotification>) {
      final current = state.value;
      if (current != null) {
        state = AsyncData([
          for (final item in current) item.id == id ? res.data : item,
        ]);
      }
      ref.invalidate(serverUnreadNotificationsProvider);
    }
  }

  Future<ApiResult<void>> markAllAsRead() async {
    final res = await ref.read(notificationRepositoryProvider).markAllAsRead();
    if (res is ApiSuccess<void>) {
      final current = state.value;
      if (current != null) {
        final nowIso = DateTime.now().toUtc().toIso8601String();
        state = AsyncData([
          for (final item in current)
            AppNotification(
              id: item.id,
              eventType: item.eventType,
              title: item.title,
              body: item.body,
              targetPath: item.targetPath,
              status: 'READ',
              readAt: item.readAt ?? nowIso,
              createdAt: item.createdAt,
              read: true,
            ),
        ]);
      }
      ref.invalidate(serverUnreadNotificationsProvider);
    }
    return res;
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final serverUnreadNotificationsProvider = FutureProvider<int>((ref) async {
  final res = await ref.read(notificationRepositoryProvider).getUnreadCount();
  return switch (res) {
    ApiSuccess(:final data) => data,
    ApiError() => 0,
  };
});

final inspectionChatThreadsProvider =
    FutureProvider<List<InspectionChatThread>>((ref) async {
      final res = await ref
          .read(inspectionRepositoryProvider)
          .listInspectionChatThreads();
      return switch (res) {
        ApiSuccess(:final data) => data,
        ApiError() => const <InspectionChatThread>[],
      };
    });

final unreadInspectionMessagesCountProvider = Provider<int>((ref) {
  final currentUserId = ref.watch(authNotifierProvider).value?.user?.id;
  final threads =
      ref.watch(inspectionChatThreadsProvider).value ??
      const <InspectionChatThread>[];
  var total = 0;
  for (final t in threads) {
    total += t.unreadCountForUser(currentUserId);
  }
  return total;
});

final totalUnreadBadgeProvider = Provider<int>((ref) {
  final notifUnread = ref.watch(serverUnreadNotificationsProvider).value ?? 0;
  final chatUnread = ref.watch(unreadContractMessagesCountProvider);
  final inspectionChatUnread = ref.watch(unreadInspectionMessagesCountProvider);
  return notifUnread + chatUnread + inspectionChatUnread;
});
