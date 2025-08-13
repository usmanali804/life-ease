// ignore_for_file: deprecated_member_use, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'dart:io';

import '../providers/ocr_setting_provider.dart';

class OCRSettingsScreen extends StatelessWidget {
  const OCRSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          // Show loading indicator while settings are loading
          if (settings.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildGeneralSettings(settings),
                const SizedBox(height: 16),
                _buildLanguageSettings(settings),
                const SizedBox(height: 16),
                _buildQualitySettings(settings),
                const SizedBox(height: 16),
                _buildStorageSettings(settings),
                const SizedBox(height: 16),
                _buildPrivacySettings(),
                const SizedBox(height: 16),
                _buildDataManagement(settings),
                const SizedBox(height: 16),
                _buildAboutSection(),
              ],
            ),
          );
        },
      ),
      // Bottom navigation is handled by the main app
    );
  }
  
  Widget _buildGeneralSettings(SettingsProvider settings) {
    return _SettingsSection(
      title: 'General',
      icon: Icons.settings,
      children: [
        _ToggleSetting(
          title: 'Dark Mode',
          subtitle: 'Switch to dark theme',
          value: settings.isDarkMode,
          onChanged: settings.setDarkMode,
        ),
        _ToggleSetting(
          title: 'Notifications',
          subtitle: 'Receive app notifications',
          value: settings.notificationsEnabled,
          onChanged: settings.setNotificationsEnabled,
        ),
        _ToggleSetting(
          title: 'Auto Save',
          subtitle: 'Automatically save extracted text',
          value: settings.autoSaveEnabled,
          onChanged: settings.setAutoSaveEnabled,
        ),
      ],
    );
  }
  
  Widget _buildLanguageSettings(SettingsProvider settings) {
    final ocrLanguages = [
      {'code': 'en', 'name': 'English'},
      {'code': 'es', 'name': 'Spanish'},
      {'code': 'fr', 'name': 'French'},
      {'code': 'de', 'name': 'German'},
      {'code': 'zh', 'name': 'Chinese'},
      {'code': 'ja', 'name': 'Japanese'},
      {'code': 'ko', 'name': 'Korean'},
      {'code': 'ar', 'name': 'Arabic'},
      {'code': 'ru', 'name': 'Russian'},
      {'code': 'pt', 'name': 'Portuguese'},
    ];
    
    final speechLanguages = [
      {'code': 'en_US', 'name': 'English (US)'},
      {'code': 'en_GB', 'name': 'English (UK)'},
      {'code': 'es_ES', 'name': 'Spanish (Spain)'},
      {'code': 'es_MX', 'name': 'Spanish (Mexico)'},
      {'code': 'fr_FR', 'name': 'French'},
      {'code': 'de_DE', 'name': 'German'},
      {'code': 'it_IT', 'name': 'Italian'},
      {'code': 'pt_BR', 'name': 'Portuguese (Brazil)'},
      {'code': 'ru_RU', 'name': 'Russian'},
      {'code': 'ja_JP', 'name': 'Japanese'},
      {'code': 'ko_KR', 'name': 'Korean'},
      {'code': 'zh_CN', 'name': 'Chinese (Mandarin)'},
      {'code': 'ar_SA', 'name': 'Arabic'},
      {'code': 'hi_IN', 'name': 'Hindi'},
    ];
    
    return _SettingsSection(
      title: 'Languages',
      icon: Icons.language,
      children: [
        _DropdownSetting(
          title: 'Default OCR Language',
          value: settings.defaultOCRLanguage,
          items: ocrLanguages,
          onChanged: settings.setDefaultOCRLanguage,
        ),
        _DropdownSetting(
          title: 'Default Speech Language',
          value: settings.defaultSpeechLanguage,
          items: speechLanguages,
          onChanged: settings.setDefaultSpeechLanguage,
        ),
      ],
    );
  }
  
  Widget _buildQualitySettings(SettingsProvider settings) {
    final qualityOptions = [
      {'code': 'low', 'name': 'Low (Faster processing)'},
      {'code': 'medium', 'name': 'Medium (Balanced)'},
      {'code': 'high', 'name': 'High (Better accuracy)'},
    ];
    
    final audioQualityOptions = [
      {'code': 'low', 'name': 'Low (8kHz)'},
      {'code': 'medium', 'name': 'Medium (16kHz)'},
      {'code': 'high', 'name': 'High (44kHz)'},
    ];
    
    return _SettingsSection(
      title: 'Quality & Performance',
      icon: Icons.tune,
      children: [
        _DropdownSetting(
          title: 'Image Quality',
          value: settings.imageQuality,
          items: qualityOptions,
          onChanged: settings.setImageQuality,
        ),
        _DropdownSetting(
          title: 'Audio Quality',
          value: settings.audioQuality,
          items: audioQualityOptions,
          onChanged: settings.setAudioQuality,
        ),
        _ToggleSetting(
          title: 'Battery Optimization',
          subtitle: 'Reduce power consumption',
          value: settings.batteryOptimizationEnabled,
          onChanged: settings.setBatteryOptimizationEnabled,
        ),
      ],
    );
  }
  
  Widget _buildStorageSettings(SettingsProvider settings) {
    return _SettingsSection(
      title: 'Storage & Backup',
      icon: Icons.cloud,
      children: [
        _ToggleSetting(
          title: 'Cloud Backup',
          subtitle: 'Backup data to cloud storage',
          value: settings.cloudBackupEnabled,
          onChanged: settings.setCloudBackupEnabled,
        ),
        _ToggleSetting(
          title: 'Offline Mode',
          subtitle: 'Enable offline functionality',
          value: settings.offlineModeEnabled,
          onChanged: settings.setOfflineModeEnabled,
        ),
        ListTile(
          leading: const Icon(Icons.storage),
          title: const Text('Clear Cache'),
          subtitle: const Text('Free up storage space'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showClearCacheDialog(),
        ),
      ],
    );
  }
  
  Widget _buildPrivacySettings() {
    return _SettingsSection(
      title: 'Privacy & Security',
      icon: Icons.security,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1976D2).withAlpha(25), // Blue with 10% opacity
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data Privacy',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'All OCR and speech processing is done locally on your device. No data is sent to external servers unless you enable cloud backup.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF388E3C).withAlpha(25), // Green with 10% opacity
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Permissions',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.camera_alt, size: 14, color: Colors.green),
                  SizedBox(width: 8),
                  Expanded(child: Text('Camera: Required for OCR scanning', style: TextStyle(fontSize: 12))),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.mic, size: 14, color: Colors.green),
                  SizedBox(width: 8),
                  Expanded(child: Text('Microphone: Required for speech recognition', style: TextStyle(fontSize: 12))),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.storage, size: 14, color: Colors.green),
                  SizedBox(width: 8),
                  Expanded(child: Text('Storage: Required to save extracted text', style: TextStyle(fontSize: 12))),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildDataManagement(SettingsProvider settings) {
    return _SettingsSection(
      title: 'Data Management',
      icon: Icons.download,
      children: [
        ListTile(
          leading: const Icon(Icons.download),
          title: const Text('Export Settings'),
          subtitle: const Text('Backup your settings'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _exportSettings(settings),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Export your settings to backup or transfer to another device.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ],
    );
  }
  
  Widget _buildAboutSection() {
    return _SettingsSection(
      title: 'About',
      icon: Icons.info,
      children: [
        const _InfoRow(label: 'Version', value: '1.0.0'),
        const _InfoRow(label: 'Build', value: '2024.01.15'),
        const _InfoRow(label: 'Platform', value: 'Flutter Mobile App'),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 16),
        const Text(
          'Made with ❤️ for mobile productivity',
          style: TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  void _showClearCacheDialog() {
    // Implementation for clearing cache
  }
  
  Future<void> _exportSettings(SettingsProvider settings) async {
    try {
      final settingsData = {
        'darkMode': settings.isDarkMode,
        'notifications': settings.notificationsEnabled,
        'autoSave': settings.autoSaveEnabled,
        'cloudBackup': settings.cloudBackupEnabled,
        'offlineMode': settings.offlineModeEnabled,
        'batteryOptimization': settings.batteryOptimizationEnabled,
        'defaultOCRLanguage': settings.defaultOCRLanguage,
        'defaultSpeechLanguage': settings.defaultSpeechLanguage,
        'audioQuality': settings.audioQuality,
        'imageQuality': settings.imageQuality,
      };
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/ocr-speech-settings.json');
      await file.writeAsString(jsonEncode(settingsData));
      
      await Share.shareXFiles([XFile(file.path)], text: 'OCR Settings Backup');
    } catch (e) {
      // Handle error
    }
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ToggleSetting extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final Function(bool) onChanged;
  
  const _ToggleSetting({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
      contentPadding: EdgeInsets.zero,
    );
  }
}

class _DropdownSetting extends StatelessWidget {
  final String title;
  final String value;
  final List<Map<String, String>> items;
  final Function(String) onChanged;
  
  const _DropdownSetting({
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item['code'],
              child: Text(item['name']!),
            );
          }).toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  
  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}