// ignore_for_file: deprecated_member_use, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/water_intake.dart';
import '../theme/app_theme.dart';

class WaterHistoryCard extends StatelessWidget {
  final List<WaterIntake> entries;

  const WaterHistoryCard({
    super.key,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: entries.isEmpty
          ? const Text(
              'No water logged yet today',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.gray600,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            )
          : Column(
              children: entries.map((entry) {
                final isLast = entry == entries.last;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.accentCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.water_drop,
                          color: AppTheme.accentCyan,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry.amount}ml at ${DateFormat('h:mm a').format(entry.timestamp)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.gray800,
                              ),
                            ),
                            Text(
                              '${entry.timestamp.hour}:00 - ${entry.timestamp.hour + 1}:00',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.gray500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(entry.amount / entry.goal * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}