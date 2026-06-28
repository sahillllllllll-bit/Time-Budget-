// lib/widgets/daily_summary.dart
import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';

class DailySummary extends StatelessWidget {
  final List<Activity> activities;

  const DailySummary({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) return const SizedBox.shrink();

    final totalBudgetSecs =
        activities.fold(0, (s, a) => s + a.budgetSeconds);
    final usedSecs = activities.fold(
        0, (s, a) => s + (a.budgetSeconds - a.remainingSeconds).clamp(0, a.budgetSeconds));
    final overtimeActivities = activities.where((a) => a.isOvertime).length;

    final usedFraction = totalBudgetSecs > 0 ? usedSecs / totalBudgetSecs : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Today's Budget",
                  style: Theme.of(context).textTheme.labelSmall),
              Text(
                '${overtimeActivities > 0 ? '⚠️ $overtimeActivities overtime' : _formatTime(usedSecs)} / ${_formatTime(totalBudgetSecs)}',
                style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      color: overtimeActivities > 0
                          ? AppTheme.accentOrange
                          : AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: usedFraction.clamp(0.0, 1.0),
              backgroundColor: AppTheme.surfaceElevated,
              valueColor: AlwaysStoppedAnimation(
                usedFraction > 0.9
                    ? AppTheme.accentRed
                    : usedFraction > 0.7
                        ? AppTheme.accentOrange
                        : AppTheme.accentGreen,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _stat(context, '${activities.length}', 'Activities'),
              const SizedBox(width: 20),
              _stat(
                  context,
                  '${activities.where((a) => a.remainingSeconds < a.budgetSeconds && !a.isOvertime).length}',
                  'In progress'),
              const SizedBox(width: 20),
              _stat(context, '${overtimeActivities}', 'Overtime',
                  highlight: overtimeActivities > 0),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label,
      {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: highlight ? AppTheme.accentRed : AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  String _formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}