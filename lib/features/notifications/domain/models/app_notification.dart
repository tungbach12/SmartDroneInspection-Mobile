class AppNotification {
  const AppNotification({
    required this.id,
    required this.eventType,
    required this.title,
    required this.body,
    required this.status,
    required this.createdAt,
    required this.read,
    this.targetPath,
    this.readAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] as String?) ?? 'SENT';
    final readFlag = json['read'] as bool?;
    return AppNotification(
      id: json['id'] as String,
      eventType: (json['eventType'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      targetPath: json['targetPath'] as String?,
      status: status,
      readAt: json['readAt'] as String?,
      createdAt: (json['createdAt'] as String?) ?? '',
      read:
          readFlag ??
          (status.toUpperCase() == 'READ' || json['readAt'] != null),
    );
  }

  final String id;
  final String eventType;
  final String title;
  final String body;
  final String? targetPath;
  final String status;
  final String? readAt;
  final String createdAt;
  final bool read;
}

class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.total,
  });

  final List<AppNotification> items;
  final int page;
  final int totalPages;
  final int total;

  bool get hasMore => page < totalPages;
}

/// Translates web notification `targetPath` values (e.g. `/client/inspections/abc/settlement`)
/// into Customer mobile GoRouter locations while rejecting unsafe external URLs.
String? resolveMobileNotificationRoute(String? targetPath) {
  if (targetPath == null || targetPath.trim().isEmpty) return null;
  final path = targetPath.trim();
  if (!path.startsWith('/') ||
      path.startsWith('//') ||
      RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:').hasMatch(path)) {
    return null;
  }

  final uri = Uri.tryParse(path);
  final cleanPath = uri?.path ?? path.split('?').first.split('#').first;
  final query = uri?.queryParameters ?? const <String, String>{};

  final reqMatch = RegExp(r'/requests/([^/?#]+)').firstMatch(cleanPath);
  if (reqMatch != null) {
    final id = reqMatch.group(1);
    if (id != null && id != 'new') {
      if (cleanPath.contains('chat') || query['tab'] == 'chat') {
        return '/requests/$id/chat';
      }
      return '/requests/$id';
    }
    return '/requests';
  }

  final inspMatch = RegExp(
    r'/inspections/([^/?#]+)(?:/([^/?#]+))?',
  ).firstMatch(cleanPath);
  if (inspMatch != null) {
    final id = inspMatch.group(1);
    final subroute = inspMatch.group(2);
    if (id != null && id.isNotEmpty) {
      if (subroute == 'report' ||
          subroute == 'review' ||
          query['tab'] == 'report') {
        return '/inspections/$id?tab=1';
      }
      if (subroute == 'settlement' || query['tab'] == 'settlement') {
        return '/inspections/$id?tab=2';
      }
      if (subroute == 'chat' || query['tab'] == 'chat') {
        return '/inspections/$id/chat';
      }
      return '/inspections/$id';
    }
  }

  final reportMatch = RegExp(r'/reports/([^/?#]+)').firstMatch(cleanPath);
  if (reportMatch != null) {
    final id = reportMatch.group(1);
    if (id != null) return '/inspections/$id?tab=1';
  }

  if (cleanPath.contains('/messages')) {
    final reqId = query['requestId'];
    if (reqId != null && reqId.isNotEmpty) {
      return '/requests/${Uri.encodeComponent(reqId)}/chat';
    }
    final inspId = query['inspectionId'];
    if (inspId != null && inspId.isNotEmpty) {
      return '/inspections/${Uri.encodeComponent(inspId)}/chat';
    }
    return '/requests';
  }

  if (cleanPath.contains('/finance-history')) {
    return '/finance-history';
  }

  final assetMatch = RegExp(r'/assets/([^/?#]+)').firstMatch(cleanPath);
  if (assetMatch != null) {
    final id = assetMatch.group(1);
    if (id != null) return '/assets/$id';
  }
  if (cleanPath.contains('/assets')) return '/assets';
  if (cleanPath.contains('/contracts')) {
    final reqId = query['requestId'];
    if (reqId != null && reqId.isNotEmpty) {
      return '/requests/${Uri.encodeComponent(reqId)}';
    }
    return '/requests';
  }
  if (cleanPath.endsWith('/dashboard')) return '/home';
  return null;
}
