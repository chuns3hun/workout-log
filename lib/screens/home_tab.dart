import 'package:flutter/material.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.parts,
    required this.goals,
    required this.doneSets,
    required this.remainingSets,
    required this.totalRemainingSets,
    required this.totalGoalSets,
  });

  final List<String> parts;
  final Map<String, int> goals;
  final int Function(String part) doneSets;
  final int Function(String part) remainingSets;
  final int totalRemainingSets;
  final int totalGoalSets;

  @override
  Widget build(BuildContext context) {
    final progress = totalGoalSets == 0
        ? 0.0
        : ((totalGoalSets - totalRemainingSets) / totalGoalSets).clamp(
            0.0,
            1.0,
          );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProgressRingCard(context, progress),
          const SizedBox(height: 12),
          _buildTotalRemaining(context),
          const SizedBox(height: 12),
          for (final part in parts) _buildPartProgress(context, part),
        ],
      ),
    );
  }

  TextStyle _captionStyle(ColorScheme colorScheme) {
    return TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant);
  }

  Widget _buildProgressRingCard(BuildContext context, double progress) {
    final colorScheme = Theme.of(context).colorScheme;
    final percent = (progress * 100).round();
    final ringColor = progress >= 1.0
        ? colorScheme.tertiary
        : colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Center(
        child: SizedBox(
          width: 128,
          height: 128,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  backgroundColor: colorScheme.outlineVariant,
                  color: ringColor,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$percent%',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '이번 주 진행률',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalRemaining(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = totalRemainingSets;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            '이번 주 남은 세트',
            style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            total == 0 ? '이번 주 목표 모두 달성' : '$total세트',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: total == 0 ? 24 : 48,
              height: 1.15,
              fontWeight: FontWeight.bold,
              color: total == 0 ? colorScheme.tertiary : colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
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
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 38,
            child: Text(
              part,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LinearProgressIndicator(
              value: goal == 0 ? 1.0 : (done >= goal ? 1.0 : done / goal),
              color: achieved ? colorScheme.tertiary : colorScheme.primary,
              backgroundColor: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(4),
              minHeight: 7,
            ),
          ),
          const SizedBox(width: 12),
          Text('$done / $goal세트', style: _captionStyle(colorScheme)),
          const SizedBox(width: 10),
          SizedBox(
            width: 72,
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
