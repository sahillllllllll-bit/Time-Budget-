// lib/widgets/activity_form.dart
import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';

class ActivityForm extends StatefulWidget {
  final Activity? existing;
  final void Function({
    required String name,
    required int budgetSeconds,
    required String colorHex,
    required String emoji,
  }) onSave;

  const ActivityForm({super.key, this.existing, required this.onSave});

  @override
  State<ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<ActivityForm> {
  late TextEditingController _nameCtrl;
  late int _hours;
  late int _minutes;
  late String _selectedColor;
  late String _selectedEmoji;

  @override
  void initState() {
    super.initState();
    final a = widget.existing;
    _nameCtrl = TextEditingController(text: a?.name ?? '');
    _hours = a != null ? a.budgetSeconds ~/ 3600 : 1;
    _minutes = a != null ? (a.budgetSeconds % 3600) ~/ 60 : 0;
    _selectedColor = a?.colorHex ?? AppTheme.presetColors[0];
    _selectedEmoji = a?.emoji ?? AppTheme.presetEmojis[0];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty) return;
    final totalSecs = (_hours * 3600) + (_minutes * 60);
    if (totalSecs == 0) return;
    widget.onSave(
      name: _nameCtrl.text.trim(),
      budgetSeconds: totalSecs,
      colorHex: _selectedColor,
      emoji: _selectedEmoji,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 20,
        right: 20,
        top: 8,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 8, bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              widget.existing == null ? 'New Activity' : 'Edit Activity',
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontSize: 22,
                  ),
            ),
            const SizedBox(height: 20),

            // Emoji picker
            Text('Icon', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: AppTheme.presetEmojis.length,
                itemBuilder: (_, i) {
                  final e = AppTheme.presetEmojis[i];
                  final selected = e == _selectedEmoji;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedEmoji = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(right: 8),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppTheme.accentPurple.withOpacity(0.2)
                            : AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppTheme.accentPurple
                              : Colors.transparent,
                        ),
                      ),
                      child: Center(
                          child: Text(e,
                              style: const TextStyle(fontSize: 20))),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Name input
            Text('Activity Name', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              autofocus: widget.existing == null,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'e.g. Content Creation',
                hintStyle: const TextStyle(color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.surfaceElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.accentPurple),
                ),
                prefixText: '$_selectedEmoji  ',
              ),
            ),

            const SizedBox(height: 20),

            // Time budget picker
            Text('Daily Budget', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _numberPicker(
                    value: _hours,
                    max: 12,
                    label: 'HRS',
                    onChanged: (v) => setState(() => _hours = v),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      ':',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _numberPicker(
                    value: _minutes,
                    max: 59,
                    label: 'MIN',
                    step: 5,
                    onChanged: (v) => setState(() => _minutes = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Color picker
            Text('Color', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: AppTheme.presetColors.length,
                itemBuilder: (_, i) {
                  final hex = AppTheme.presetColors[i];
                  final color = Color(int.parse('FF${hex.replaceAll('#', '')}',
                      radix: 16));
                  final selected = hex == _selectedColor;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = hex),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(right: 10),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? AppTheme.textPrimary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            // Save button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.accentPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  widget.existing == null ? 'Create Activity' : 'Save Changes',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberPicker({
    required int value,
    required int max,
    required String label,
    required void Function(int) onChanged,
    int step = 1,
  }) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 4),
        Row(
          children: [
            _nudgeBtn(
              icon: Icons.remove,
              onTap: () {
                final next = (value - step).clamp(0, max);
                onChanged(next);
              },
            ),
            const SizedBox(width: 12),
            Text(
              value.toString().padLeft(2, '0'),
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 12),
            _nudgeBtn(
              icon: Icons.add,
              onTap: () {
                final next = (value + step).clamp(0, max);
                onChanged(next);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _nudgeBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.border),
        ),
        child: Icon(icon, color: AppTheme.textSecondary, size: 18),
      ),
    );
  }
}