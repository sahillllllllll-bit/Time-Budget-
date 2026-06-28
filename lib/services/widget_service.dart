// lib/services/widget_service.dart
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity.dart';

class WidgetService {
  static const _widgetChannel = MethodChannel('com.example.time_budget/widget');

  Future<void> init() async {}

  Future<void> updateWidget(List<Activity> activities) async {
    // Use a raw SharedPreferences write WITHOUT the flutter. prefix
    // by writing directly via the platform channel to a known file,
    // OR we keep using shared_preferences (which adds flutter. prefix)
    // and make sure Kotlin reads with flutter. prefix — which it already does.
    final prefs = await SharedPreferences.getInstance();
    final running = activities.where((a) => a.isRunning).firstOrNull;

    if (running != null) {
      await prefs.setString('widget_active_id',  running.id);
      await prefs.setString('widget_name',       running.name);
      await prefs.setString('widget_emoji',      running.emoji);
      await prefs.setString('widget_time',       running.displayTime);
      await prefs.setBool('widget_is_running',   true);
      await prefs.setBool('widget_is_overtime',  running.isOvertime);
      try { await _widgetChannel.invokeMethod('startWidgetService'); } catch (_) {}
    } else {
      await prefs.setString('widget_active_id', '');
      await prefs.setString('widget_name',      '');
      await prefs.setString('widget_emoji',     '');
      await prefs.setString('widget_time',      '');
      await prefs.setBool('widget_is_running',  false);
      await prefs.setBool('widget_is_overtime', false);
      try { await _widgetChannel.invokeMethod('stopWidgetService'); } catch (_) {}
    }

    // Write all activities list
    await prefs.setInt('widget_activity_count', activities.length);
    for (int i = 0; i < activities.length; i++) {
      final a = activities[i];
      await prefs.setString('widget_act_${i}_id',       a.id);
      await prefs.setString('widget_act_${i}_name',     a.name);
      await prefs.setString('widget_act_${i}_emoji',    a.emoji);
      await prefs.setString('widget_act_${i}_time',     a.displayTime);
      await prefs.setBool('widget_act_${i}_running',    a.isRunning);
      await prefs.setBool('widget_act_${i}_overtime',   a.isOvertime);
    }

    // Force widget refresh via platform channel
    try { await _widgetChannel.invokeMethod('refreshWidget'); } catch (_) {}
  }
}