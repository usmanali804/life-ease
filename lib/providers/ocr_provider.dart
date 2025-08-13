// ignore_for_file: unnecessary_import

import 'dart:io';
// ignore: unused_import
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:life_ease/services/ocr_service.dart';
import 'package:life_ease/services/ocr_api_service.dart';
import 'package:life_ease/services/ai_service.dart';
import 'package:flutter/material.dart';

class OCRProvider with ChangeNotifier {
  final OCRService _ocrService = OCRService();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isProcessing = false;
  String _extractedText = '';
  String get extractedText => _extractedText;
  set extractedText(String value) {
    _extractedText = value;
    notifyListeners();
  }

  String _editableText = '';
  bool _isEditing = false;
  double _progress = 0.0;
  String _selectedLanguage = 'en';
  File? _capturedImage;
  CameraController? _cameraController;
  String? _errorMessage;
  Map<String, dynamic>? _extractedData;

  // AI Processing
  bool _isAIProcessing = false;
  String _aiResponse = '';

  bool get isAIProcessing => _isAIProcessing;
  String get aiResponse => _aiResponse;

  bool get isProcessing => _isProcessing;
  String get editableText => _editableText;
  bool get isEditing => _isEditing;
  double get progress => _progress;
  String get selectedLanguage => _selectedLanguage;
  File? get capturedImage => _capturedImage;
  CameraController? get cameraController => _cameraController;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get extractedData => _extractedData;

  final List<Map<String, String>> languages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'es', 'name': 'Spanish'},
    {'code': 'fr', 'name': 'French'},
    {'code': 'de', 'name': 'German'},
    {'code': 'it', 'name': 'Italian'},
    {'code': 'pt', 'name': 'Portuguese'},
    {'code': 'ru', 'name': 'Russian'},
    {'code': 'zh', 'name': 'Chinese'},
    {'code': 'ja', 'name': 'Japanese'},
    {'code': 'ko', 'name': 'Korean'},
    {'code': 'ar', 'name': 'Arabic'},
    {'code': 'hi', 'name': 'Hindi'},
  ];

  Future<void> initializeCamera() async {
    if (_cameraController != null && _cameraController!.value.isInitialized) {
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.back,
            orElse: () => cameras.first,
          ),
          ResolutionPreset.high,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        );

        await _cameraController!.initialize();
        notifyListeners();
      }
    } catch (e) {
      _handleError('Failed to initialize camera: $e');
    }
  }

  Future<void> capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      _handleError('Camera not initialized');
      return;
    }

    try {
      _isProcessing = true;
      _errorMessage = null;
      _updateProgress(0.1);

      final XFile image = await _cameraController!.takePicture();
      _capturedImage = File(image.path);
      _updateProgress(0.3);

      await processImage(_capturedImage!);
    } catch (e) {
      _handleError('Error capturing photo: $e');
    } finally {
      _isProcessing = false;
      _updateProgress(1.0);
    }
  }

  Future<void> pickImageFromGallery() async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _updateProgress(0.1);

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          // On web, get bytes and pass filename
          final bytes = await image.readAsBytes();
          _updateProgress(0.3);
          await processImage(bytes, fileName: image.name);
        } else {
          // On mobile/desktop, use File
          _capturedImage = File(image.path);
          _updateProgress(0.3);
          await processImage(_capturedImage!);
        }
      }
    } catch (e) {
      _handleError('Error picking image: $e');
    } finally {
      _isProcessing = false;
      _updateProgress(1.0);
    }
  }

  Future<void> processImage(dynamic imageFileOrBytes,
      {String? fileName}) async {
    _isProcessing = true;
    _errorMessage = null;
    _updateProgress(0.2);
    try {
      // Use backend API for OCR, support both web and mobile/desktop
      final response = await OcrApiService.uploadImage(
        imageFileOrBytes,
        fileName: fileName,
      );
      _updateProgress(0.8);
      if (response['success'] == true) {
        _extractedData = response['data'];
        _extractedText = _formatExtractedData(_extractedData);
        _editableText = _extractedText;
      } else {
        throw Exception('OCR API did not return success');
      }
    } catch (apiError) {
      debugPrint('API processing failed: $apiError');
      _handleError('Failed to process image: $apiError');
    } finally {
      _isProcessing = false;
      _updateProgress(1.0);
      notifyListeners();
    }
  }

  String _formatExtractedData(Map<String, dynamic>? data) {
    if (data == null) return '';

    final buffer = StringBuffer();
    data.forEach((key, value) {
      if (value is Map) {
        buffer.writeln('$key:');
        value.forEach((subKey, subValue) {
          buffer.writeln('  $subKey: $subValue');
        });
      } else if (value is List) {
        buffer.writeln('$key:');
        for (var item in value) {
          buffer.writeln('  - $item');
        }
      } else {
        buffer.writeln('$key: $value');
      }
      buffer.writeln();
    });

    return buffer.toString().trim();
  }

  void setSelectedLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
    // Remove the editing check as it's not needed here
    // The editing state should be managed separately
  }

  void updateEditableText(String text) {
    _isEditing = !_isEditing; // Toggle editing state
    if (!_isEditing) {
      // Only update the text when finishing editing
      _editableText = text;
    }
    notifyListeners();
  }

  void resetOCR() {
    _extractedText = '';
    _editableText = '';
    _isEditing = false;
    _capturedImage = null;
    _errorMessage = null;
    _progress = 0.0;
    _isProcessing = false;
    _extractedData = null;
    notifyListeners();
  }

  void _updateProgress(double value) {
    if ((_progress - value).abs() > 0.01) {
      _progress = value.clamp(0.0, 1.0);
      notifyListeners();
    }
  }

  void _handleError(String message) {
    _errorMessage = message;
    debugPrint('OCR Error: $message');
    notifyListeners();
  }

  // AI Analysis
  Future<void> analyzeWithAI({String? customPrompt}) async {
    if (_editableText.trim().isEmpty) return;

    _isAIProcessing = true;
    _aiResponse = '';
    _errorMessage = null;
    notifyListeners();

    try {
      _aiResponse = await AIService.analyzeText(
        _editableText,
        customPrompt: customPrompt,
      );
    } catch (e) {
      _errorMessage = 'Failed to analyze text with AI: $e';
    } finally {
      _isAIProcessing = false;
      notifyListeners();
    }
  }

  void clearAIResponse() {
    _aiResponse = '';
    notifyListeners();
  }

  void disposeCamera() {
    _cameraController?.dispose();
    _cameraController = null;
    notifyListeners();
  }

  @override
  void dispose() {
    disposeCamera();
    _ocrService.dispose();
    super.dispose();
  }
}
