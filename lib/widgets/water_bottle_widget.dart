// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WaterBottleWidget extends StatelessWidget {
  final int currentIntake;
  final int dailyGoal;
  final double progressPercentage;

  const WaterBottleWidget({
    super.key,
    required this.currentIntake,
    required this.dailyGoal,
    required this.progressPercentage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 80,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.accentCyan, width: 3),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      height: (160 - 6) * (progressPercentage / 100),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.accentCyan, Color(0xFF06B6D4)],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        borderRadius: BorderRadius.circular(37),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Icon(
          Icons.water_drop_rounded,
          color: AppTheme.accentCyan,
          size: 32,
        ),
        const SizedBox(height: 16),
        Text(
          '${(currentIntake / 1000).toStringAsFixed(1)}L',
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: AppTheme.accentCyan,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'of ${(dailyGoal / 1000).toStringAsFixed(1)}L goal',
          style: const TextStyle(
            fontSize: 16,
            color: AppTheme.gray600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.successGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${progressPercentage.round()}% complete',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.successGreen,
            ),
          ),
        ),
      ],
    );
  }
}