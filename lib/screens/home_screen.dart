// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/water_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_container.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/activity_item.dart';
import '../widgets/meta_chat_bot.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(),
                _buildContent(context),
                const SizedBox(height: 24), // Add some padding at the bottom
              ],
            ),
          ),
          // Add MetaChatBot to the home screen
          const Positioned(
            right: 16,
            bottom: 16,
            child: MetaChatBot(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return GradientContainer(
      colors: const [AppTheme.secondaryBlue, AppTheme.primaryBlue],
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Good Morning!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ready to make today productive?',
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
          _buildQuickActionsSection(context),
          const SizedBox(height: 32),
          _buildRecentActivitySection(),
        ],
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Today\'s Progress',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray800,
          ),
        ),
        const SizedBox(height: 16),
        Consumer2<TaskProvider, WaterProvider>(
          builder: (context, taskProvider, waterProvider, child) {
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                StatCard(
                  title: 'Tasks Today',
                  value: '${taskProvider.completedCount}',
                  total: '${taskProvider.totalCount}',
                  color: AppTheme.primaryBlue,
                  icon: Icons.check_box_rounded,
                ),
                StatCard(
                  title: 'Water Intake',
                  value: '${(waterProvider.currentIntake / 1000).toStringAsFixed(1)}L',
                  total: '${(waterProvider.dailyGoal / 1000).toStringAsFixed(1)}L',
                  color: AppTheme.accentCyan,
                  icon: Icons.water_drop_rounded,
                ),
                const StatCard(
                  title: 'Streak',
                  value: '7',
                  total: 'days',
                  color: AppTheme.successGreen,
                  icon: Icons.trending_up_rounded,
                ),
                const StatCard(
                  title: 'This Week',
                  value: '28',
                  total: 'tasks',
                  color: AppTheme.purple,
                  icon: Icons.calendar_today_rounded,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray800,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Add Task',
                subtitle: 'Create a new task',
                color: AppTheme.primaryBlue,
                onTap: () => _navigateToTab(context, 1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Log Water',
                subtitle: 'Track your intake',
                color: AppTheme.accentCyan,
                onTap: () => _navigateToTab(context, 2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray800,
          ),
        ),
        const SizedBox(height: 16),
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
          child: const Column(
            children: [
              ActivityItem(
                title: 'Completed "Morning Exercise"',
                time: '2 hours ago',
                color: AppTheme.successGreen,
              ),
              ActivityItem(
                title: 'Logged 500ml water',
                time: '3 hours ago',
                color: AppTheme.accentCyan,
              ),
              ActivityItem(
                title: 'Created "Team Meeting" task',
                time: 'Yesterday',
                color: AppTheme.primaryBlue,
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _navigateToTab(BuildContext context, int index) {
    // This would typically be handled by the parent widget
    // For now, we'll just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Navigate to tab $index'),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}