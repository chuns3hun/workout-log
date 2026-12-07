import 'package:flutter/material.dart';

class GoalSettingTab extends StatefulWidget {
  const GoalSettingTab({
    super.key,
    required this.parts,
    required this.currentGoals,
    required this.onSaveGoals,
  });

  final List<String> parts;
  final Map<String, int> currentGoals;
  final ValueChanged<Map<String, int>> onSaveGoals;

  @override
  State<GoalSettingTab> createState() => _GoalSettingTabState();
}

class _GoalSettingTabState extends State<GoalSettingTab> {
  late final Map<String, TextEditingController> _controllers;
  final Map<String, String?> _errors = {};

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final part in widget.parts)
        part: TextEditingController(
          text: (widget.currentGoals[part] ?? 0).toString(),
        ),
    };
  }

  @override
  void didUpdateWidget(covariant GoalSettingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentGoals != widget.currentGoals) {
      for (final part in widget.parts) {
        final next = (widget.currentGoals[part] ?? 0).toString();
        if (_controllers[part]!.text != next) {
          _controllers[part]!.text = next;
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _saveGoals() {
    final newGoals = <String, int>{};
    final newErrors = <String, String?>{};
    var hasError = false;

    for (final part in widget.parts) {
      final text = _controllers[part]!.text.trim();
      final value = int.tryParse(text);
      if (value == null || value < 1 || value > 50) {
        newErrors[part] = '1 이상 50 이하 숫자를 입력하세요';
        hasError = true;
      } else {
        newGoals[part] = value;
        newErrors[part] = null;
      }
    }

    setState(() {
      _errors
        ..clear()
        ..addAll(newErrors);
    });

    if (!hasError) {
      widget.onSaveGoals(newGoals);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '부위별 주간 목표 세트 수를 설정합니다 (1~50세트).',
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final part in widget.parts) ...[
              TextField(
                key: ValueKey('goal_input_$part'),
                controller: _controllers[part],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: '$part 목표 세트 수',
                  errorText: _errors[part],
                  suffixText: '세트',
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _saveGoals, child: const Text('저장')),
          ],
        ),
      ),
    );
  }
}
