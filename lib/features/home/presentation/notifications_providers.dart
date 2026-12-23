import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_home_data.dart';
import '../domain/home_models.dart';

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final unreadCountProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => n.unread).length,
);

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => mockNotifications();

  void add(AppNotification notification) => state = [notification, ...state];

  void markRead(String id) =>
      state = [for (final n in state) n.id == id ? n.asRead() : n];
}
