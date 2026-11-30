import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../data/models/notification_model.dart';
import '../../domain/entities/app_notification.dart';

/// User setting: turn in-app notifications on or off (saved on the device).
class NotificationsEnabledNotifier extends Notifier<bool> {
  static const _key = 'notifications_enabled';

  Box<String> get _box => Hive.box<String>('settings');

  @override
  bool build() => _box.get(_key) != 'false';

  void set(bool value) {
    state = value;
    _box.put(_key, value.toString());
  }
}

final notificationsEnabledProvider =
    NotifierProvider<NotificationsEnabledNotifier, bool>(
  NotificationsEnabledNotifier.new,
);

/// The logged-in user's notifications. Watching the user id means it reloads
/// on login and is empty after logout; each account has its own list.
class NotificationsNotifier extends Notifier<List<AppNotification>> {
  static const _maxItems = 100;

  Box<String> get _box => Hive.box<String>('notifications');

  @override
  List<AppNotification> build() {
    final userId = ref.watch(authViewModelProvider.select((s) => s.user?.id));
    if (userId == null) return const [];
    return _load(userId);
  }

  List<AppNotification> _load(String userId) {
    final raw = _box.get(userId);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const []; // corrupted data: start clean
    }
  }

  void _save(List<AppNotification> list) {
    final userId = ref.read(authViewModelProvider).user?.id;
    if (userId == null) return;
    state = list;
    _box.put(userId, jsonEncode(list.map(NotificationModel.toJson).toList()));
  }

  bool has(NotificationType type, String refId) =>
      state.any((n) => n.type == type && n.refId == refId);

  void add({
    required NotificationType type,
    required String title,
    required String body,
    String? refId,
  }) {
    if (!ref.read(notificationsEnabledProvider)) return;
    final item = AppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      title: title,
      body: body,
      createdAt: DateTime.now(),
      refId: refId,
    );
    _save([item, ...state].take(_maxItems).toList());
  }

  void markRead(String id) => _save([
        for (final n in state) n.id == id ? n.copyWith(read: true) : n,
      ]);

  void markAllRead() => _save([for (final n in state) n.copyWith(read: true)]);

  void remove(String id) => _save(state.where((n) => n.id != id).toList());

  void clear() => _save(const []);
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

final unreadNotificationsProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.read).length;
});