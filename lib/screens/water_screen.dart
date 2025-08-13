// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/water_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_container.dart';
import '../widgets/water_bottle_widget.dart';
import '../widgets/quick_add_button.dart';
import '../widgets/water_history_card.dart';
import '../widgets/achievement_card.dart';

class WaterScreen extends StatelessWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize water provider when screen is first built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final waterProvider = Provider.of<WaterProvider>(context, listen: false);
      waterProvider.initialize();
    });

    return Scaffold(
      body: Consumer<WaterProvider>(
        builder: (context, waterProvider, child) {
          if (waterProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (waterProvider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  waterProvider.error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          
          return RefreshIndicator(
            onRefresh: () => waterProvider.loadTodaysData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(),
                  _buildContent(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return GradientContainer(
      colors: const [AppTheme.accentCyan, AppTheme.accentCyanDark],
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Water Tracker',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Stay hydrated, stay healthy',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProgressSection(context),
          const SizedBox(height: 32),
          _buildQuickAddSection(context),
          const SizedBox(height: 32),
          _buildHistorySection(context),
          const SizedBox(height: 32),
          _buildAchievementSection(context),
        ],
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    return Consumer<WaterProvider>(
      builder: (context, waterProvider, child) {
        return Column(
          children: [
            WaterBottleWidget(
              currentIntake: waterProvider.currentIntake,
              dailyGoal: waterProvider.dailyGoal,
              progressPercentage: waterProvider.progressPercentage,
            ),
            const SizedBox(height: 24),
            Container(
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
              child: Column(
                children: [
                  Text(
                    waterProvider.getMotivationalMessage(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.gray800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (waterProvider.remainingAmount > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${waterProvider.remainingAmount}ml to go!',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.gray600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickAddSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Add',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray800,
          ),
        ),
        const SizedBox(height: 16),
        Consumer<WaterProvider>(
          builder: (context, waterProvider, child) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: QuickAddButton(
                        amount: 250,
                        onTap: () => waterProvider.addWaterIntake(250),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickAddButton(
                        amount: 300,
                        onTap: () => waterProvider.addWaterIntake(300),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickAddButton(
                        amount: 500,
                        onTap: () => waterProvider.addWaterIntake(500),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickAddButton(
                        amount: 750,
                        onTap: () => waterProvider.addWaterIntake(750),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => waterProvider.addWaterIntake(250),
                        icon: const Icon(Icons.add),
                        label: const Text('Add 250ml'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.successGreen,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Show a dialog to confirm removal
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Remove Last Entry'),
                              content: const Text('Are you sure you want to remove your last water intake?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    // TODO: Implement remove last entry functionality
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Removing entries is not yet implemented'),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                  },
                                  child: const Text('Remove'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.remove),
                        label: const Text('Remove Last'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.errorRed,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildHistorySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Today\'s History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray800,
          ),
        ),
        const SizedBox(height: 16),
        Consumer<WaterProvider>(
          builder: (context, waterProvider, child) {
            return WaterHistoryCard(entries: waterProvider.entries);
          },
        ),
      ],
    );
  }

  Widget _buildAchievementSection(BuildContext context) {
    return Consumer<WaterProvider>(
      builder: (context, waterProvider, child) {
        if (!waterProvider.goalReached) return const SizedBox.shrink();
        
        return const AchievementCard(
          title: 'Goal Achieved!',
          description: 'Congratulations on reaching your daily water goal!',
          color: AppTheme.successGreen,
        );
      },
    );
  }
}