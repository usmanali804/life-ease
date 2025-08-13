// ignore_for_file: unnecessary_import

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;

class OcrApiService {
  static const String baseUrl = 'https://378355bf05f6.ngrok-free.app/api/ocr';

  // Upload image and get OCR data
  static Future<Map<String, dynamic>> uploadImage(dynamic imageFileOrBytes,
      {String? fileName}) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
      if (kIsWeb) {
        // Web: imageFileOrBytes should be Uint8List, fileName required
        if (imageFileOrBytes is Uint8List && fileName != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            imageFileOrBytes,
            filename: fileName,
            contentType: MediaType(
                'image', path.extension(fileName).replaceAll('.', '')),
          ));
        } else {
          throw Exception('For web, provide Uint8List and fileName');
        }
      } else {
        // Mobile/Desktop: imageFileOrBytes is File
        var file = imageFileOrBytes as File;
        var stream = http.ByteStream(file.openRead());
        var length = await file.length();
        var multipartFile = http.MultipartFile(
          'image',
          stream,
          length,
          filename: path.basename(file.path),
          contentType:
              MediaType('image', path.extension(file.path).replaceAll('.', '')),
        );
        request.files.add(multipartFile);
      }
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(responseData);
      } else {
        throw Exception('Failed to upload image: ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  // Get all OCR data
  static Future<List<dynamic>> getOcrData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/data'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? [];
      } else {
        throw Exception('Failed to load OCR data');
      }
    } catch (e) {
      throw Exception('Error fetching OCR data: $e');
    }
  }
}
