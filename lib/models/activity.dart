// lib/models/activity.dart
import 'dart:ui';

class Activity {
  final String id;
  String name;
  int budgetSeconds;       // total daily budget
  int remainingSeconds;    // countdown value
  bool isRunning;
  bool isOvertime;
  String colorHex;
  String emoji;
  DateTime? lastResetDate;

  Activity({
    required this.id,
    required this.name,
    required this.budgetSeconds,
    required this.remainingSeconds,
    this.isRunning = false,
    this.isOvertime = false,
    this.colorHex = '#6C63FF',
    this.emoji = '⏱️',
    this.lastResetDate,
  });

  int get overtimeSeconds =>
      isOvertime ? (remainingSeconds.abs()) : 0;

  double get progressFraction {
    if (budgetSeconds == 0) return 0;
    if (isOvertime) return 1.0;
    return 1.0 - (remainingSeconds / budgetSeconds);
  }

  Color get color {
    final hex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  String get displayTime {
    final secs = remainingSeconds.abs();
    final h = secs ~/ 3600;
    final m = (secs % 3600) ~/ 60;
    final s = secs % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get statusLabel {
    if (isOvertime) return '+${_formatOvertime()} overtime';
    if (isRunning) return 'Running';
    if (remainingSeconds == budgetSeconds) return 'Not started';
    return 'Paused';
  }

  String _formatOvertime() {
    final secs = remainingSeconds.abs();
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'budgetSeconds': budgetSeconds,
    'remainingSeconds': remainingSeconds,
    'isRunning': isRunning,
    'isOvertime': isOvertime,
    'colorHex': colorHex,
    'emoji': emoji,
    'lastResetDate': lastResetDate?.toIso8601String(),
  };

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
    id: json['id'],
    name: json['name'],
    budgetSeconds: json['budgetSeconds'],
    remainingSeconds: json['remainingSeconds'],
    isRunning: json['isRunning'] ?? false,
    isOvertime: json['isOvertime'] ?? false,
    colorHex: json['colorHex'] ?? '#6C63FF',
    emoji: json['emoji'] ?? '⏱️',
    lastResetDate: json['lastResetDate'] != null
        ? DateTime.parse(json['lastResetDate'])
        : null,
  );

  Activity copyWith({
    String? name,
    int? budgetSeconds,
    int? remainingSeconds,
    bool? isRunning,
    bool? isOvertime,
    String? colorHex,
    String? emoji,
    DateTime? lastResetDate,
  }) =>
      Activity(
        id: id,
        name: name ?? this.name,
        budgetSeconds: budgetSeconds ?? this.budgetSeconds,
        remainingSeconds: remainingSeconds ?? this.remainingSeconds,
        isRunning: isRunning ?? this.isRunning,
        isOvertime: isOvertime ?? this.isOvertime,
        colorHex: colorHex ?? this.colorHex,
        emoji: emoji ?? this.emoji,
        lastResetDate: lastResetDate ?? this.lastResetDate,
      );
}