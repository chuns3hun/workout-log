import 'package:flutter/material.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.parts,
    required this.goals,
    required this.doneSets,
    required this.remainingSets,
    required this.totalRemainingSets,
  });

  final List<String> parts;
  final Map<String, int> goals;
  final int Function(String part) doneSets;
  final int Function(String part) remainingSets;
  final int totalRemainingSets;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTotalRemaining(context),
          const SizedBox(height: 8),
          for (final part in parts) _buildPartProgress(context, part),
        ],
      ),
    );
  }

  TextStyle _captionStyle(ColorScheme colorScheme) {
    return TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant);
  }

  Widget _buildTotalRemaining(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = totalRemainingSets;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '이번 주 남은 세트',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            total == 0 ? '이번 주 목표 모두 달성' : '$total세트',
            style: TextStyle(
              fontSize: 48,
              height: 1.1,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text('5개 부위 합계', style: _captionStyle(colorScheme)),
        ],
      ),
    );
  }

  Widget _buildPartProgress(BuildContext context, String part) {
    final colorScheme = Theme.of(context).colorScheme;
    final goal = goals[part] ?? 0;
    final done = doneSets(part);
    final left = remainingSets(part);
    final achieved = left == 0;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: achieved
            ? colorScheme.surfaceContainerHighest
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              part,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: achieved
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LinearProgressIndicator(
              value: goal == 0 ? 1.0 : (done >= goal ? 1.0 : done / goal),
              color: achieved ? colorScheme.tertiary : colorScheme.primary,
              backgroundColor: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(4),
              minHeight: 6,
            ),
          ),
          const SizedBox(width: 10),
          Text('$done / $goal세트', style: _captionStyle(colorScheme)),
          const SizedBox(width: 8),
          SizedBox(
            width: 68,
            child: Text(
              achieved ? '목표 달성' : '$left세트 남음',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: achieved ? colorScheme.tertiary : colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
