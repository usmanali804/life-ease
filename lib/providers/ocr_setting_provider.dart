import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _isLoading = true;
  
  // Default values
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _autoSaveEnabled = true;
  bool _cloudBackupEnabled = false;
  bool _offlineModeEnabled = true;
  bool _batteryOptimizationEnabled = true;
  String _defaultOCRLanguage = 'en';
  String _defaultSpeechLanguage = 'en_US';
  String _audioQuality = 'high';
  String _imageQuality = 'high';
  
  SettingsProvider(Future<SharedPreferences> prefsFuture) {
    _loadSettings(prefsFuture);
  }
  
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get autoSaveEnabled => _autoSaveEnabled;
  bool get cloudBackupEnabled => _cloudBackupEnabled;
  bool get offlineModeEnabled => _offlineModeEnabled;
  bool get batteryOptimizationEnabled => _batteryOptimizationEnabled;
  String get defaultOCRLanguage => _defaultOCRLanguage;
  String get defaultSpeechLanguage => _defaultSpeechLanguage;
  String get audioQuality => _audioQuality;
  String get imageQuality => _imageQuality;
  
  Future<void> _loadSettings(Future<SharedPreferences> prefsFuture) async {
    try {
      _prefs = await prefsFuture;
      _isDarkMode = _prefs.getBool('dark_mode') ?? _isDarkMode;
      _notificationsEnabled = _prefs.getBool('notifications') ?? _notificationsEnabled;
      _autoSaveEnabled = _prefs.getBool('auto_save') ?? _autoSaveEnabled;
      _cloudBackupEnabled = _prefs.getBool('cloud_backup') ?? _cloudBackupEnabled;
      _offlineModeEnabled = _prefs.getBool('offline_mode') ?? _offlineModeEnabled;
      _batteryOptimizationEnabled = _prefs.getBool('battery_optimization') ?? _batteryOptimizationEnabled;
      _defaultOCRLanguage = _prefs.getString('default_ocr_language') ?? _defaultOCRLanguage;
      _defaultSpeechLanguage = _prefs.getString('default_speech_language') ?? _defaultSpeechLanguage;
      _audioQuality = _prefs.getString('audio_quality') ?? _audioQuality;
      _imageQuality = _prefs.getString('image_quality') ?? _imageQuality;
    } catch (e) {
      debugPrint('Error loading settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Method to reload settings if needed
  Future<void> loadSettings() async {
    await _loadSettings(SharedPreferences.getInstance());
  }
  
  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _prefs.setBool('dark_mode', value);
    notifyListeners();
  }
  
  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _prefs.setBool('notifications', value);
    notifyListeners();
  }
  
  Future<void> setAutoSaveEnabled(bool value) async {
    _autoSaveEnabled = value;
    await _prefs.setBool('auto_save', value);
    notifyListeners();
  }
  
  Future<void> setCloudBackupEnabled(bool value) async {
    _cloudBackupEnabled = value;
    await _prefs.setBool('cloud_backup', value);
    notifyListeners();
  }
  
  Future<void> setOfflineModeEnabled(bool value) async {
    _offlineModeEnabled = value;
    await _prefs.setBool('offline_mode', value);
    notifyListeners();
  }
  
  Future<void> setBatteryOptimizationEnabled(bool value) async {
    _batteryOptimizationEnabled = value;
    await _prefs.setBool('battery_optimization', value);
    notifyListeners();
  }
  
  Future<void> setDefaultOCRLanguage(String value) async {
    _defaultOCRLanguage = value;
    await _prefs.setString('default_ocr_language', value);
    notifyListeners();
  }
  
  Future<void> setDefaultSpeechLanguage(String value) async {
    _defaultSpeechLanguage = value;
    await _prefs.setString('default_speech_language', value);
    notifyListeners();
  }
  
  Future<void> setAudioQuality(String value) async {
    _audioQuality = value;
    await _prefs.setString('audio_quality', value);
    notifyListeners();
  }
  
  Future<void> setImageQuality(String value) async {
    _imageQuality = value;
    await _prefs.setString('image_quality', value);
    notifyListeners();
  }
}