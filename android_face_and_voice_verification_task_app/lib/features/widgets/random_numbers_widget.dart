import 'package:android_face_and_voice_verification_task_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class RandomNumbersDisplay extends StatelessWidget {
  final bool showNumbers;
  final String? numbers;

  const RandomNumbersDisplay({super.key, required this.showNumbers, this.numbers});

  @override
  Widget build(BuildContext context) {
    if (!showNumbers || numbers == null) {
      return const SizedBox(height: 80); // Spacer when not showing numbers
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        const Text(
          "Read these numbers aloud:",
          style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          numbers!,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 48,
            fontWeight: FontWeight.bold,
            letterSpacing: 8.0,
          ),
        ),
      ],
    );
  }
}