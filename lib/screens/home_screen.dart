// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/timer_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/activity_card.dart';
import '../widgets/activity_form.dart';
import '../widgets/daily_summary.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openForm(BuildContext context, {String? editId}) {
    final ctrl = context.read<TimerController>();
    final existing = editId != null
        ? ctrl.activities.firstWhere((a) => a.id == editId)
        : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ActivityForm(
        existing: existing,
        onSave: ({
          required name,
          required budgetSeconds,
          required colorHex,
          required emoji,
        }) {
          if (editId != null) {
            ctrl.updateActivity(
              id: editId,
              name: name,
              budgetSeconds: budgetSeconds,
              colorHex: colorHex,
              emoji: emoji,
            );
          } else {
            ctrl.addActivity(
              name: name,
              budgetSeconds: budgetSeconds,
              colorHex: colorHex,
              emoji: emoji,
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Time Budget'),
            Text(
              _todayLabel(),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _openForm(context),
            tooltip: 'Add activity',
          ),
        ],
      ),
      body: Consumer<TimerController>(
        builder: (context, ctrl, _) {
          if (!ctrl.isLoaded) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accentPurple),
            );
          }

          if (ctrl.activities.isEmpty) {
            return _emptyState(context);
          }

          return Column(
            children: [
              DailySummary(activities: ctrl.activities),
              Expanded(
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: ctrl.activities.length,
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) newIndex--;
                    final item = ctrl.activities.removeAt(oldIndex);
                    ctrl.activities.insert(newIndex, item);
                    ctrl.notifyListeners();
                  },
                  itemBuilder: (_, i) {
                    final activity = ctrl.activities[i];
                    return ActivityCard(
                      key: ValueKey(activity.id),
                      activity: activity,
                      onToggle: () => ctrl.toggleActivity(activity.id),
                      onReset: () => ctrl.resetActivity(activity.id),
                      onEdit: () =>
                          _openForm(context, editId: activity.id),
                      onDelete: () => _confirmDelete(context, ctrl, activity.id, activity.name),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: AppTheme.accentPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Activity',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
             color: AppTheme.accentPurple.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('⏱️', style: TextStyle(fontSize: 44)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No activities yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first time budget\nand start tracking your day.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create Activity'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentPurple,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, TimerController ctrl, String id, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete "$name"?',
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'This will remove the activity and all its progress.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ctrl.deleteActivity(id);
            },
            style: FilledButton.styleFrom(
                backgroundColor: AppTheme.accentRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}