import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:life_ease/theme/app_theme.dart';
import 'package:life_ease/widgets/setting_switch_tile.dart';
import 'package:life_ease/widgets/setting_tile.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _inAppNotifications = true;
  bool _marketingEmails = false;
  bool _promotionalNotifications = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  String _notificationSound = 'Default';
  String _notificationPriority = 'High';
  final List<String> _notificationSounds = [
    'Default',
    'Chime',
    'Bell',
    'Ding',
    'Note',
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _emailNotifications = prefs.getBool('email_notifications') ?? true;
      _pushNotifications = prefs.getBool('push_notifications') ?? true;
      _inAppNotifications = prefs.getBool('in_app_notifications') ?? true;
      _marketingEmails = prefs.getBool('marketing_emails') ?? false;
      _promotionalNotifications = 
          prefs.getBool('promotional_notifications') ?? false;
      _soundEnabled = prefs.getBool('notification_sound') ?? true;
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      _notificationSound = 
          prefs.getString('notification_sound_type') ?? 'Default';
      _notificationPriority = 
          prefs.getString('notification_priority') ?? 'High';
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

  void _showNotificationSoundDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Notification Sound'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _notificationSounds.length,
              itemBuilder: (context, index) {
                final sound = _notificationSounds[index];
                return RadioListTile<String>(
                  title: Text(sound),
                  value: sound,
                  groupValue: _notificationSound,
                  onChanged: (value) {
                    setState(() {
                      _notificationSound = value!;
                      _saveSetting('notification_sound_type', value);
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showNotificationPriorityDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Notification Priority'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('High'),
                value: 'High',
                groupValue: _notificationPriority,
                onChanged: (value) {
                  setState(() {
                    _notificationPriority = value!;
                    _saveSetting('notification_priority', value);
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('Medium'),
                value: 'Medium',
                groupValue: _notificationPriority,
                onChanged: (value) {
                  setState(() {
                    _notificationPriority = value!;
                    _saveSetting('notification_priority', value);
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('Low'),
                value: 'Low',
                groupValue: _notificationPriority,
                onChanged: (value) {
                  setState(() {
                    _notificationPriority = value!;
                    _saveSetting('notification_priority', value);
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Notifications Toggle
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded, 
                        size: 28, color: AppTheme.primaryColor),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifications',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Enable or disable all notifications',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _notificationsEnabled,
                      onChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                          _saveSetting('notifications_enabled', value);
                        });
                      },
                      activeColor: AppTheme.primaryColor,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Notification Types
            if (_notificationsEnabled) ...[
              _buildSectionTitle('Notification Types'),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    SettingSwitchTile(
                      title: 'Email Notifications',
                      subtitle: 'Receive notifications via email',
                      icon: Icons.email_rounded,
                      color: AppTheme.accentCyan,
                      value: _emailNotifications,
                      onChanged: (value) {
                        setState(() {
                          _emailNotifications = value;
                          _saveSetting('email_notifications', value);
                        });
                      },
                    ),
                    SettingSwitchTile(
                      title: 'Push Notifications',
                      subtitle: 'Receive push notifications on your device',
                      icon: Icons.notifications_rounded,
                      color: AppTheme.warningAmber,
                      value: _pushNotifications,
                      onChanged: (value) {
                        setState(() {
                          _pushNotifications = value;
                          _saveSetting('push_notifications', value);
                        });
                      },
                    ),
                    SettingSwitchTile(
                      title: 'In-App Notifications',
                      subtitle: 'Show notifications within the app',
                      icon: Icons.message_rounded,
                      color: AppTheme.successGreen,
                      value: _inAppNotifications,
                      onChanged: (value) {
                        setState(() {
                          _inAppNotifications = value;
                          _saveSetting('in_app_notifications', value);
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Notification Preferences
              _buildSectionTitle('Notification Preferences'),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    SettingSwitchTile(
                      title: 'Marketing Emails',
                      subtitle: 'Receive marketing and promotional emails',
                      icon: Icons.mark_email_read_rounded,
                      color: AppTheme.purple,
                      value: _marketingEmails,
                      onChanged: (value) {
                        setState(() {
                          _marketingEmails = value;
                          _saveSetting('marketing_emails', value);
                        });
                      },
                    ),
                    SettingSwitchTile(
                      title: 'Promotional Notifications',
                      subtitle: 'Receive special offers and updates',
                      icon: Icons.local_offer_rounded,
                      color: AppTheme.purple,
                      value: _promotionalNotifications,
                      onChanged: (value) {
                        setState(() {
                          _promotionalNotifications = value;
                          _saveSetting('promotional_notifications', value);
                        });
                      },
                    ),
                    SettingSwitchTile(
                      title: 'Sound',
                      subtitle: 'Play sound for notifications',
                      icon: Icons.volume_up_rounded,
                      color: AppTheme.accentCyan,
                      value: _soundEnabled,
                      onChanged: (value) {
                        setState(() {
                          _soundEnabled = value;
                          _saveSetting('notification_sound', value);
                        });
                      },
                    ),
                    SettingTile(
                      title: 'Notification Sound',
                      subtitle: _notificationSound,
                      icon: Icons.music_note_rounded,
                      color: AppTheme.primaryColor,
                      onTap: _showNotificationSoundDialog,
                    ),
                    SettingSwitchTile(
                      title: 'Vibration',
                      subtitle: 'Vibrate for notifications',
                      icon: Icons.vibration_rounded,
                      color: AppTheme.warningAmber,
                      value: _vibrationEnabled,
                      onChanged: (value) {
                        setState(() {
                          _vibrationEnabled = value;
                          _saveSetting('vibration_enabled', value);
                        });
                      },
                    ),
                    SettingTile(
                      title: 'Notification Priority',
                      subtitle: _notificationPriority,
                      icon: Icons.priority_high_rounded,
                      color: AppTheme.errorRed,
                      onTap: _showNotificationPriorityDialog,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Notification Schedule
              _buildSectionTitle('Notification Schedule'),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.schedule_rounded, 
                            color: AppTheme.primaryColor),
                        title: Text('Quiet Hours'),
                        subtitle: Text('Set a schedule to mute notifications'),
                        trailing: Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.brightness == Brightness.dark 
              ? Colors.grey.shade300 
              : Colors.black87,
        ),
      ),
    );
  }
}
