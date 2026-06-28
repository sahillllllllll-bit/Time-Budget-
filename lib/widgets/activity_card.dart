// lib/widgets/activity_card.dart
import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';

class ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onToggle;
  final VoidCallback onReset;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ActivityCard({
    super.key,
    required this.activity,
    required this.onToggle,
    required this.onReset,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = activity.isOvertime ? AppTheme.accentRed : activity.color;
    final progress = activity.progressFraction.clamp(0.0, 1.0);

    return GestureDetector(
      onLongPress: () => _showActions(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: activity.isRunning
                ? color.withAlpha(153)
                : AppTheme.border,
            width: activity.isRunning ? 1.5 : 1,
          ),
          boxShadow: activity.isRunning
              ? [
                  BoxShadow(
                    color: color.withAlpha(38),
                    blurRadius: 20,
                    spreadRadius: 2,
                  )
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppTheme.surfaceElevated,
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 3,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withAlpha(30),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(activity.emoji,
                          style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (activity.isRunning)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                        color: color.withAlpha(204),
                                        blurRadius: 4)
                                  ],
                                ),
                              ),
                            Text(
                              activity.statusLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(
                                    color: activity.isOvertime
                                        ? AppTheme.accentRed
                                        : activity.isRunning
                                            ? color
                                            : AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        (activity.isOvertime ? '+' : '') + activity.displayTime,
                        style: TextStyle(
                          color: activity.isOvertime
                              ? AppTheme.accentRed
                              : AppTheme.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'of ${_formatBudget(activity.budgetSeconds)}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: onToggle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: activity.isRunning
                            ? color.withAlpha(38)
                            : color,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        activity.isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: activity.isRunning ? color : AppTheme.bg,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatBudget(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    if (h > 0 && m > 0) return '${h}h ${m}m';
    if (h > 0) return '${h}h';
    return '${m}m';
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${activity.emoji} ${activity.name}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 16),
            _actionTile(context, Icons.refresh_rounded, 'Reset timer', onReset),
            _actionTile(context, Icons.edit_rounded, 'Edit activity', onEdit),
            _actionTile(
              context,
              Icons.delete_outline_rounded,
              'Delete activity',
              onDelete,
              color: AppTheme.accentRed,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback action, {
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.textSecondary),
      title: Text(
        label,
        style: TextStyle(
            color: color ?? AppTheme.textPrimary, fontWeight: FontWeight.w500),
      ),
      onTap: () {
        Navigator.pop(context);
        action();
      },
    );
  }
}