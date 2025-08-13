// ignore: unused_import
// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechProvider extends ChangeNotifier {
  final SpeechToText _speechToText = SpeechToText();
  
  bool _isListening = false;
  bool _isPaused = false;
  bool _isAvailable = false;
  String _transcript = '';
  String _interimTranscript = '';
  String _selectedLanguage = 'en_US';
  double _confidence = 0.0;
  
  bool get isListening => _isListening;
  bool get isPaused => _isPaused;
  bool get isAvailable => _isAvailable;
  String get transcript => _transcript;
  String get interimTranscript => _interimTranscript;
  String get selectedLanguage => _selectedLanguage;
  double get confidence => _confidence;
  
  final List<Map<String, String>> languages = [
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
    {'code': 'ur_PK', 'name': 'Urdu'},
  ];
  
  Future<void> initialize() async {
    try {
      // Request microphone permission
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        debugPrint('Microphone permission denied');
        return;
      }
      
      _isAvailable = await _speechToText.initialize(
        onError: (error) {
          debugPrint('Speech recognition error: $error');
          _isListening = false;
          _isPaused = false;
          notifyListeners();
        },
        onStatus: (status) {
          debugPrint('Speech recognition status: $status');
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
            _isPaused = false;
            notifyListeners();
          }
        },
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing speech recognition: $e');
      _isAvailable = false;
      notifyListeners();
    }
  }
  
  Future<void> startListening() async {
    if (!_isAvailable) {
      await initialize();
    }
    
    if (_isAvailable && !_isListening) {
      try {
        await _speechToText.listen(
          onResult: (result) {
            if (result.finalResult) {
              _transcript += '${result.recognizedWords} ';
              _interimTranscript = '';
            } else {
              _interimTranscript = result.recognizedWords;
            }
            _confidence = result.confidence;
            notifyListeners();
          },
          localeId: _selectedLanguage,
          listenFor: const Duration(minutes: 10),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: false,
        );
        
        _isListening = true;
        _isPaused = false;
        notifyListeners();
      } catch (e) {
        debugPrint('Error starting speech recognition: $e');
      }
    }
  }
  
  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
      _isPaused = false;
      notifyListeners();
    }
  }
  
  Future<void> pauseListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isPaused = true;
      _isListening = false;
      notifyListeners();
    }
  }
  
  Future<void> resumeListening() async {
    if (_isPaused) {
      await startListening();
    }
  }
  
  void setSelectedLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }
  
  void clearTranscript() {
    _transcript = '';
    _interimTranscript = '';
    _confidence = 0.0;
    notifyListeners();
  }
  
  String get fullTranscript => _transcript + _interimTranscript;
}