// lib/services/notification_service.dart
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static const _timerChannelId = 'timer_channel';
  static const _overtimeChannelId = 'overtime_channel';
  static const _notifId = 1;

  // Action IDs — must match Kotlin BroadcastReceiver
  static const actionPause  = 'ACTION_PAUSE';
  static const actionResume = 'ACTION_RESUME';
  static const actionStop   = 'ACTION_STOP';

  // MethodChannel so Kotlin can call back into Dart
  static const _channel = MethodChannel('com.example.time_budget/timer');

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Called once from TimerController.init()
  Future<void> init(
    Future<void> Function(String action) onAction,
  ) async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload ?? '';
        onAction(payload);
      },
    );

    final AndroidFlutterLocalNotificationsPlugin? androidImpl =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _timerChannelId,
        'Timer',
        description: 'Shows active activity timer',
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
      ),
    );

    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _overtimeChannelId,
        'Overtime Alert',
        description: 'Alerts when time budget is exceeded',
        importance: Importance.high,
      ),
    );

    // Listen for actions from Kotlin BroadcastReceiver
    _channel.setMethodCallHandler((call) async {
      await onAction(call.method);
    });
  }

  Future<void> showTimerNotification({
    required String activityName,
    required String emoji,
    required String timeDisplay,
    required bool isOvertime,
    required bool isRunning,
  }) async {
    final overtimePrefix = isOvertime ? '🔴 OVERTIME ' : '';
    final statusIcon = isRunning ? '▶' : '⏸';

    final androidDetails = AndroidNotificationDetails(
      _timerChannelId,
      'Timer',
      channelDescription: 'Shows active activity timer',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      showWhen: false,
      playSound: false,
      enableVibration: false,
      styleInformation: BigTextStyleInformation(
        '$overtimePrefix$timeDisplay remaining',
        contentTitle: '$statusIcon $emoji $activityName',
      ),
      actions: [
        AndroidNotificationAction(
          isRunning ? actionPause : actionResume,
          isRunning ? 'Pause' : 'Resume',
          showsUserInterface: false,
          cancelNotification: false,
        ),
        AndroidNotificationAction(
          actionStop,
          'Stop',
          showsUserInterface: false,
          cancelNotification: false,
        ),
      ],
    );

    await _plugin.show(
      _notifId,
      '$statusIcon $emoji $activityName',
      '$overtimePrefix$timeDisplay remaining',
      NotificationDetails(android: androidDetails),
    );
  }

  Future<void> showOvertimeAlert(String activityName, String emoji) async {
    final androidDetails = AndroidNotificationDetails(
      _overtimeChannelId,
      'Overtime Alert',
      channelDescription: 'Alerts when time budget is exceeded',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      autoCancel: true,
    );
    await _plugin.show(
      2,
      '⚠️ Time budget exceeded!',
      '$emoji $activityName has gone over its budget.',
      NotificationDetails(android: androidDetails),
    );
  }

  Future<void> cancel() async {
    await _plugin.cancel(_notifId);
  }
}