import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_service.g.dart';

// ── Plugin singleton ──────────────────────────────────────────────────────────

final _plugin = FlutterLocalNotificationsPlugin();

// ── Initialisation ────────────────────────────────────────────────────────────

Future<void> initNotifications() async {
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  const ios     = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );
  await _plugin.initialize(
    const InitializationSettings(android: android, iOS: ios),
  );

  // Request Android 13+ POST_NOTIFICATIONS permission
  await _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();
}

// ── Service ───────────────────────────────────────────────────────────────────

class NotificationService {
  static const _budgetChannelId   = 'budget_alerts';
  static const _budgetChannelName = 'Budget Alerts';

  Future<void> showBudgetAlert({
    required int    id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _budgetChannelId,
      _budgetChannelName,
      channelDescription: 'Alerts when you are approaching or over a budget',
      importance: Importance.high,
      priority:   Priority.high,
      icon:       '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();
    const details    = NotificationDetails(
        android: androidDetails, iOS: iosDetails);

    await _plugin.show(id, title, body, details);
  }
}

// ── Riverpod provider ─────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) => NotificationService();