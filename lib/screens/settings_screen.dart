// ignore_for_file: avoid_returning_null_for_void

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:life_ease/theme/app_theme.dart';
import 'package:life_ease/widgets/setting_switch_tile.dart';
import 'package:life_ease/widgets/setting_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _biometricAuth = false;
  bool _hapticFeedback = true;
  String _selectedLanguage = 'English';
  String _selectedTheme = 'System';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('dark_mode') ?? false;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _biometricAuth = prefs.getBool('biometric_auth') ?? false;
      _hapticFeedback = prefs.getBool('haptic_feedback') ?? true;
      _selectedLanguage = prefs.getString('selected_language') ?? 'English';
      _selectedTheme = prefs.getString('selected_theme') ?? 'System';
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  void _showLanguageDialog() {
    final languages = ['English', 'Spanish', 'French', 'German', 'Chinese'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: languages.length,
            itemBuilder: (context, index) {
              final language = languages[index];
              return RadioListTile<String>(
                title: Text(language),
                value: language,
                groupValue: _selectedLanguage,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedLanguage = value);
                    _saveSetting('selected_language', value);
                    Navigator.pop(context);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showThemeDialog() {
    final themes = ['System', 'Light', 'Dark'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: themes.length,
            itemBuilder: (context, index) {
              final theme = themes[index];
              return RadioListTile<String>(
                title: Text(theme),
                value: theme,
                groupValue: _selectedTheme,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedTheme = value);
                    _saveSetting('selected_theme', value);
                    // Apply theme change logic here
                    Navigator.pop(context);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Settings Section
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'App Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gray800,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26), // 0.1 opacity
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SettingSwitchTile(
                    title: 'Dark Mode',
                    subtitle: 'Enable dark theme',
                    icon: Icons.dark_mode_rounded,
                    color: AppTheme.purple,
                    value: _darkMode,
                    onChanged: (value) async {
                      setState(() => _darkMode = value);
                      await _saveSetting('dark_mode', value);
                      // Add theme change logic here
                    },
                  ),
                  SettingTile(
                    title: 'Theme',
                    subtitle: _selectedTheme,
                    icon: Icons.palette_rounded,
                    color: AppTheme.primaryBlue,
                    onTap: _showThemeDialog,
                  ),
                  SettingTile(
                    title: 'Language',
                    subtitle: _selectedLanguage,
                    icon: Icons.language_rounded,
                    color: AppTheme.successGreen,
                    onTap: _showLanguageDialog,
                  ),
                  SettingSwitchTile(
                    title: 'Haptic Feedback',
                    subtitle: 'Vibrate on interaction',
                    icon: Icons.vibration_rounded,
                    color: AppTheme.warningAmber,
                    value: _hapticFeedback,
                    onChanged: (value) async {
                      setState(() => _hapticFeedback = value);
                      await _saveSetting('haptic_feedback', value);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Notifications Section
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gray800,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26), // 0.1 opacity
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SettingSwitchTile(
                    title: 'Enable Notifications',
                    subtitle: 'Receive app notifications',
                    icon: Icons.notifications_active_rounded,
                    color: AppTheme.purple,
                    value: _notificationsEnabled,
                    onChanged: (value) async {
                      setState(() => _notificationsEnabled = value);
                      await _saveSetting('notifications_enabled', value);
                    },
                  ),
                  if (_notificationsEnabled) ...[
                    // Only show these if notifications are enabled
                    SettingSwitchTile(
                      title: 'Email Notifications',
                      subtitle: 'Receive email updates',
                      icon: Icons.email_rounded,
                      color: AppTheme.accentCyan,
                      value: true,
                      onChanged: (value) {
                        // Handle email notifications change
                        return;
                      },
                    ),
                    SettingSwitchTile(
                      title: 'Push Notifications',
                      subtitle: 'Receive push notifications',
                      icon: Icons.notifications_rounded,
                      color: AppTheme.warningAmber,
                      value: true,
                      onChanged: (value) {
                        // Handle push notifications change
                        return;
                      },
                    ),
                  ]
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Security Section
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Security',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gray800,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26), // 0.1 opacity
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SettingSwitchTile(
                    title: 'Biometric Authentication',
                    subtitle: 'Use fingerprint or face ID',
                    icon: Icons.fingerprint_rounded,
                    color: AppTheme.successGreen,
                    value: _biometricAuth,
                    onChanged: (value) {
                      setState(() => _biometricAuth = value);
                      _saveSetting('biometric_auth', value);
                      return null;
                    },
                  ),
                  SettingTile(
                    title: 'Change Password',
                    subtitle: 'Update your password',
                    icon: Icons.lock_rounded,
                    color: AppTheme.primaryBlue,
                    onTap: () {
                      // Navigate to change password screen
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Navigate to change password screen'),
                          backgroundColor: AppTheme.primaryBlue,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // About Section
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'About',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gray800,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26), // 0.1 opacity
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SettingTile(
                    title: 'App Version',
                    subtitle: '1.0.0',
                    icon: Icons.info_rounded,
                    color: AppTheme.gray600,
                    onTap: () {},
                  ),
                  SettingTile(
                    title: 'Terms of Service',
                    subtitle: 'View terms and conditions',
                    icon: Icons.description_rounded,
                    color: AppTheme.gray600,
                    onTap: () {
                      // Show terms of service
                      showLicensePage(
                        context: context,
                        applicationName: 'Life Ease',
                        applicationVersion: '1.0.0',
                      );
                    },
                  ),
                  SettingTile(
                    title: 'Privacy Policy',
                    subtitle: 'View our privacy policy',
                    icon: Icons.privacy_tip_rounded,
                    color: AppTheme.gray600,
                    onTap: () {
                      // Show privacy policy
                      showAboutDialog(
                        context: context,
                        applicationName: 'Life Ease',
                        applicationVersion: '1.0.0',
                        children: [
                          const Text('Privacy Policy content goes here.'),
                        ],
                      );
                    },

                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
