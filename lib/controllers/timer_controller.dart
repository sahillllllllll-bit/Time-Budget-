// lib/controllers/timer_controller.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/activity.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../services/widget_service.dart';

class TimerController extends ChangeNotifier {
  final _storage      = StorageService();
  final _notifications = NotificationService();
  final _widgetSvc    = WidgetService();
  final _uuid         = const Uuid();

  List<Activity> activities = [];
  Timer? _ticker;
  bool _loaded = false;

  bool get isLoaded => _loaded;

  Activity? get runningActivity =>
      activities.where((a) => a.isRunning).firstOrNull;

  // ── Init ──────────────────────────────────────────────────────
  Future<void> init() async {
    await _notifications.init(_handleNotificationAction);
    await _widgetSvc.init();
    await _loadAndReset();
    _startTicker();
    _loaded = true;
    notifyListeners();
  }

  /// Handles actions from notification buttons AND widget buttons (via MethodChannel)
  Future<void> _handleNotificationAction(String action) async {
    switch (action) {
      case NotificationService.actionPause:
        final running = runningActivity;
        if (running != null) pauseActivity(running.id);
        break;
      case NotificationService.actionResume:
        final paused = activities
            .where((a) => !a.isRunning && a.remainingSeconds < a.budgetSeconds)
            .firstOrNull;
        if (paused != null) toggleActivity(paused.id);
        break;
      case NotificationService.actionStop:
        final running = runningActivity;
        if (running != null) stopActivity(running.id);
        break;
      default:
        // Widget play action: "PLAY:activityId"
        if (action.startsWith('PLAY:')) {
          final id = action.substring(5);
          toggleActivity(id);
        }
    }
  }

  // ── Daily Reset ───────────────────────────────────────────────
  Future<void> _loadAndReset() async {
    final saved = await _storage.loadActivities();
    final today = _todayKey();
    activities = saved.map((a) {
      final lastKey = a.lastResetDate != null ? _dateKey(a.lastResetDate!) : '';
      if (lastKey != today) {
        return a.copyWith(
          remainingSeconds: a.budgetSeconds,
          isRunning: false,
          isOvertime: false,
          lastResetDate: DateTime.now(),
        );
      }
      return a;
    }).toList();
    await _save();
  }

  String _todayKey() => _dateKey(DateTime.now());
  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  // ── Ticker ────────────────────────────────────────────────────
  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    bool changed = false;
    bool overtimeAlert = false;
    String? overtimeName;
    String? overtimeEmoji;

    for (int i = 0; i < activities.length; i++) {
      final a = activities[i];
      if (!a.isRunning) continue;

      changed = true;
      final newRemaining = a.remainingSeconds - 1;
      final nowOvertime  = newRemaining < 0;

      if (nowOvertime && !a.isOvertime) {
        overtimeAlert = true;
        overtimeName  = a.name;
        overtimeEmoji = a.emoji;
      }

      activities[i] = a.copyWith(
        remainingSeconds: newRemaining,
        isOvertime: nowOvertime,
      );
    }

    if (changed) {
      notifyListeners();
      _save();
      _updateNotification();
      _widgetSvc.updateWidget(activities);

      if (overtimeAlert && overtimeName != null) {
        _notifications.showOvertimeAlert(overtimeName!, overtimeEmoji!);
      }

      _checkMidnightReset();
    }
  }

  void _checkMidnightReset() {
    final now = DateTime.now();
    if (now.hour == 0 && now.minute == 0 && now.second == 0) {
      _loadAndReset();
    }
  }

  // ── Play / Pause / Stop ───────────────────────────────────────
  void toggleActivity(String id) {
    for (int i = 0; i < activities.length; i++) {
      final a = activities[i];
      if (a.id == id) {
        final nowRunning = !a.isRunning;
        activities[i] = a.copyWith(isRunning: nowRunning);
        if (nowRunning) {
          // Pause all others
          for (int j = 0; j < activities.length; j++) {
            if (j != i && activities[j].isRunning) {
              activities[j] = activities[j].copyWith(isRunning: false);
            }
          }
        }
      }
    }

    if (runningActivity == null) {
      _notifications.cancel();
    } else {
      _updateNotification();
    }

    _save();
    _widgetSvc.updateWidget(activities);
    notifyListeners();
  }

  void pauseActivity(String id) {
    for (int i = 0; i < activities.length; i++) {
      if (activities[i].id == id && activities[i].isRunning) {
        activities[i] = activities[i].copyWith(isRunning: false);
      }
    }
    _notifications.cancel();
    _save();
    _widgetSvc.updateWidget(activities);
    notifyListeners();
  }

  void stopActivity(String id) {
    for (int i = 0; i < activities.length; i++) {
      if (activities[i].id == id) {
        activities[i] = activities[i].copyWith(isRunning: false);
      }
    }
    _notifications.cancel();
    _save();
    _widgetSvc.updateWidget(activities);
    notifyListeners();
  }

  void resetActivity(String id) {
    for (int i = 0; i < activities.length; i++) {
      if (activities[i].id == id) {
        final a = activities[i];
        activities[i] = a.copyWith(
          remainingSeconds: a.budgetSeconds,
          isRunning: false,
          isOvertime: false,
        );
      }
    }
    _notifications.cancel();
    _save();
    _widgetSvc.updateWidget(activities);
    notifyListeners();
  }

  // ── CRUD ──────────────────────────────────────────────────────
  void addActivity({
    required String name,
    required int budgetSeconds,
    required String colorHex,
    required String emoji,
  }) {
    activities.add(Activity(
      id: _uuid.v4(),
      name: name,
      budgetSeconds: budgetSeconds,
      remainingSeconds: budgetSeconds,
      colorHex: colorHex,
      emoji: emoji,
      lastResetDate: DateTime.now(),
    ));
    _save();
    _widgetSvc.updateWidget(activities);
    notifyListeners();
  }

  void updateActivity({
    required String id,
    required String name,
    required int budgetSeconds,
    required String colorHex,
    required String emoji,
  }) {
    for (int i = 0; i < activities.length; i++) {
      if (activities[i].id == id) {
        final a = activities[i];
        final used = a.budgetSeconds - a.remainingSeconds;
        activities[i] = a.copyWith(
          name: name,
          budgetSeconds: budgetSeconds,
          colorHex: colorHex,
          emoji: emoji,
          remainingSeconds: (budgetSeconds - used).clamp(0, budgetSeconds),
        );
      }
    }
    _save();
    _widgetSvc.updateWidget(activities);
    notifyListeners();
  }

  void deleteActivity(String id) {
    activities.removeWhere((a) => a.id == id);
    _save();
    _widgetSvc.updateWidget(activities);
    notifyListeners();
  }

  // ── Internal ──────────────────────────────────────────────────
  Future<void> _save() => _storage.saveActivities(activities);

  void _updateNotification() {
    final active = runningActivity;
    if (active == null) return;
    _notifications.showTimerNotification(
      activityName: active.name,
      emoji: active.emoji,
      timeDisplay: active.displayTime,
      isOvertime: active.isOvertime,
      isRunning: active.isRunning,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}