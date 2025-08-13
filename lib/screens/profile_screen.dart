// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, deprecated_member_use, prefer_interpolation_to_compose_strings, unnecessary_nullable_for_final_variable_declarations, unused_element

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/water_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_container.dart';
import '../widgets/stat_card.dart';
import '../widgets/menu_item.dart';
import 'package:life_ease/widgets/achievement_card.dart';
import 'edit_profile_screen.dart';
import 'privacy_security_screen.dart';
import 'settings_screen.dart';
import 'help_support_screen.dart';
import 'notifications_screen.dart';
import 'history_screen.dart';
import 'ocr_setting_screen.dart';

Widget _buildAvatarPlaceholder(String? text, double size) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.blue[200],
      shape: BoxShape.circle,
    ),
    child: Center(
      child: Text(
        text ?? 'U',
        style: TextStyle(
          fontSize: size * 0.48, // 48% of the container size
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            _buildContent(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    
    // Use the first letter of the username or email as the avatar text
    final String? displayText = user?.name?.isNotEmpty == true 
        ? user!.name![0].toUpperCase() 
        : user?.email.isNotEmpty == true 
            ? user!.email[0].toUpperCase() 
            : 'U';

    return GradientContainer(
      colors: const [AppTheme.purple, AppTheme.purpleDark],
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      color: Colors.blue[100],
                    ),
                    child: user?.profileImage?.isNotEmpty == true
                        ? ClipOval(
                            child: Image.network(
                              user!.profileImage!,
                              fit: BoxFit.cover,
                              width: 100,
                              height: 100,
                              errorBuilder: (context, error, stackTrace) => 
                                  _buildAvatarPlaceholder(displayText, 100),
                            ),
                          )
                        : _buildAvatarPlaceholder(displayText, 100),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.successGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                user?.name ?? user?.username ?? 'User',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (user != null && user.email.isNotEmpty == true) ...[
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              if (user != null && user.createdAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Member since ${DateTime.parse(user.createdAt!).month}/${DateTime.parse(user.createdAt!).year}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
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
          _buildAchievementSection(),
          const SizedBox(height: 32),
          _buildMenuSection(context),
          const SizedBox(height: 32),
          _buildLogoutSection(context),
          const SizedBox(height: 24),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Progress',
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
                  title: 'Tasks Completed',
                  value: '128',
                  total: '',
                  color: AppTheme.primaryBlue,
                  icon: Icons.emoji_events_rounded,
                ),
                const StatCard(
                  title: 'Day Streak',
                  value: '7',
                  total: '',
                  color: AppTheme.successGreen,
                  icon: Icons.trending_up_rounded,
                ),
                const StatCard(
                  title: 'Total Days',
                  value: '45',
                  total: '',
                  color: AppTheme.warningAmber,
                  icon: Icons.calendar_today_rounded,
                ),
                const StatCard(
                  title: 'Water Goals',
                  value: '32',
                  total: '',
                  color: AppTheme.accentCyan,
                  icon: Icons.emoji_events_rounded,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildAchievementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Achievement',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray800,
          ),
        ),
        const SizedBox(height: 16),
        const AchievementCard(
          title: 'Week Warrior!',
          description: 'Completed tasks for 7 days straight',
          color: AppTheme.successGreen,
          icon: Icons.emoji_events_rounded,
        ),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Account',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.gray800,
          ),
        ),
        const SizedBox(height: 16),
        Container(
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
              MenuItem(
                title: 'Edit Profile',
                subtitle: 'Update your personal information',
                icon: Icons.edit_rounded,
                color: AppTheme.primaryBlue,
                onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EditProfileScreen(),
                      ),
                    ),
              ),
              MenuItem(
                title: 'Notifications',
                subtitle: 'Manage your notification preferences',
                icon: Icons.notifications_rounded,
                color: AppTheme.warningAmber,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsScreen(),
                  ),
                ),
              ),
              MenuItem(
                title: 'Privacy & Security',
                subtitle: 'Control your privacy settings',
                icon: Icons.security_rounded,
                color: AppTheme.successGreen,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PrivacySecurityScreen(),
                  ),
                ),
              ),
              MenuItem(
                title: 'Settings',
                subtitle: 'App preferences and configuration',
                icon: Icons.settings_rounded,
                color: AppTheme.gray600,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                ),
              ),
              MenuItem(
                title: 'History',
                subtitle: 'View your OCR and speech history',
                icon: Icons.history_rounded,
                color: AppTheme.primaryBlue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryScreen(),
                  ),
                ),
              ),
              MenuItem(
                title: 'OCR & Speech',
                subtitle: 'Configure OCR and speech settings',
                icon: Icons.text_fields_rounded,
                color: AppTheme.primaryBlue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OCRSettingsScreen(),
                  ),
                ),
              ),
              MenuItem(
                title: 'Help & Support',
                subtitle: 'Get help and contact support',
                icon: Icons.help_rounded,
                color: AppTheme.purple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HelpSupportScreen(),
                  ),
                ),
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutSection(BuildContext context) {
    return GestureDetector(
      onTap: () => _showLogoutDialog(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.errorRed.withOpacity(0.2)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: AppTheme.errorRed),
            SizedBox(width: 12),
            Text(
              'Sign Out',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.errorRed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return const Column(
      children: [
        Text(
          'Life Ease v1.0.0',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.gray600,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Made with ❤️ for productivity',
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.gray500,
          ),
        ),
      ],
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Close the dialog
              Navigator.of(context).pop();

              try {
                await context.read<AuthProvider>().logout();

                if (context.mounted) {
                  // Show success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Signed out successfully'),
                      backgroundColor: AppTheme.successGreen,
                    ),
                  );
                  // Navigate to login screen and remove all previous routes
                  Navigator.of(context, rootNavigator: true)
                      .pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: AppTheme.errorRed,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );
  }
}
