import '../../domain/entities/app_notification.dart';

/// JSON conversion for the local store.
class NotificationModel {
  NotificationModel._();

  static Map<String, dynamic> toJson(AppNotification n) => {
        'id': n.id,
        'type': n.type.name,
        'title': n.title,
        'body': n.body,
        'createdAt': n.createdAt.toIso8601String(),
        'refId': n.refId,
        'read': n.read,
      };

  static AppNotification fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        type: NotificationType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => NotificationType.system,
        ),
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ??
                DateTime.now(),
        refId: json['refId'] as String?,
        read: json['read'] as bool? ?? false,
      );
}