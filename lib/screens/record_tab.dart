import 'package:flutter/material.dart';

class RecordTab extends StatelessWidget {
  const RecordTab({
    super.key,
    required this.exerciseChips,
    required this.hasSelectedExercise,
    required this.lastRecordText,
    required this.exerciseError,
    required this.weightController,
    required this.repsController,
    required this.weightError,
    required this.repsError,
    required this.recordMessage,
    required this.onAddExercise,
    required this.onSaveSet,
  });

  final List<Widget> exerciseChips;
  final bool hasSelectedExercise;
  final String lastRecordText;
  final String? exerciseError;
  final TextEditingController weightController;
  final TextEditingController repsController;
  final String? weightError;
  final String? repsError;
  final String? recordMessage;
  final VoidCallback onAddExercise;
  final VoidCallback onSaveSet;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '세트 기록',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: onAddExercise,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('종목 추가'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: exerciseChips),
          if (hasSelectedExercise)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(lastRecordText, style: const TextStyle(fontSize: 13)),
            ),
          if (exerciseError != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                exerciseError!,
                style: TextStyle(color: colorScheme.error, fontSize: 12),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildSetInputField(
                controller: weightController,
                label: '무게 (kg)',
                errorText: weightError,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(width: 10),
              _buildSetInputField(
                controller: repsController,
                label: '횟수',
                errorText: repsError,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recordMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                recordMessage!,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ElevatedButton(
            onPressed: onSaveSet,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('기록'),
          ),
        ],
      ),
    );
  }

  Widget _buildSetInputField({
    required TextEditingController controller,
    required String label,
    required String? errorText,
    required TextInputType keyboardType,
  }) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
      ),
    );
  }
}
