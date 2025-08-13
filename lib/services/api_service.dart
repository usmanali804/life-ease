// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // For MediaType

class ApiService {
  static const String baseUrl = 'https://378355bf05f6.ngrok-free.app/api';
  static const String apiBaseURL = 'https://378355bf05f6.ngrok-free.app/api';


  // Get full image URL
  static String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';

    // If it's already a full URL, return as is
    if (imagePath.startsWith('http')) {
      return imagePath;
    }

    // If it starts with a slash, it's a relative path
    if (imagePath.startsWith('/')) {
      // Make sure we don't add a duplicate /uploads
      if (imagePath.startsWith('/uploads/')) {
        return 'https://378355bf05f6.ngrok-free.app' + imagePath;
      }
      return 'https://378355bf05f6.ngrok-free.app/uploads' + imagePath;
    }

    // If it's just a filename, add the /uploads/ prefix
    return 'https://378355bf05f6.ngrok-free.app/uploads/' + imagePath;
  }

  // Headers
  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
      };

  static Map<String, String> _getAuthHeaders(String token) => {
        ..._headers,
        'Authorization': 'Bearer $token',
      };

  // Auth endpoints
  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    try {
      print('🚀 Attempting to register with email: $email');
      print('🌐 Sending request to: $baseUrl/users/register');

      final requestBody = {
        'username': name.trim(), // Using 'username' instead of 'name'
        'email': email.trim().toLowerCase(),
        'password': password,
      };

      final requestBodyJson = jsonEncode(requestBody);
      print('📦 Request body: $requestBody');
      print('📦 Request body (JSON): $requestBodyJson');

      print('🔄 Sending registration request...');
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/register'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: requestBodyJson,
          )
          .timeout(const Duration(seconds: 10));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return responseBody;
      } else {
        final errorMessage = responseBody['message'] ??
            responseBody['error'] ??
            'Registration failed';
        print('Registration error: $errorMessage');
        throw Exception(errorMessage);
      }
    } on http.ClientException catch (e) {
      print('HTTP Client Exception: $e');
      throw Exception(
          'Failed to connect to the server. Please check your internet connection.');
    } on FormatException catch (e) {
      print('JSON Format Exception: $e');
      throw Exception('Invalid response from server');
    } catch (e) {
      print('Unexpected error: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      print('Attempting to login with email: $email');
      print('Sending request to: $baseUrl/users/login');

      final response = await http
          .post(
            Uri.parse('$baseUrl/users/login'),
            headers: _headers,
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        print('Login error: ${error.toString()}');
        throw Exception(error['message'] ?? 'Failed to login');
      }
    } on http.ClientException catch (e) {
      print('HTTP Client Exception: $e');
      throw Exception(
          'Failed to connect to the server. Please check your internet connection.');
    } on FormatException catch (e) {
      print('JSON Format Exception: $e');
      throw Exception('Invalid response from server');
    } catch (e) {
      print('Unexpected error: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/profile'),
      headers: _getAuthHeaders(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  static Future<void> logout(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/logout'),
      headers: _getAuthHeaders(token),
    );

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  static Future<Map<String, dynamic>> updateProfile(
      String token, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/profile'),
        headers: _getAuthHeaders(token),
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(jsonDecode(response.body)['message']);
      }
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> uploadProfileImage(
      String token, dynamic imageSource) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/users/profile/image'),
      );

      // Add authorization header
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      // Handle different types of image sources (File for mobile, Uint8List for web)
      if (imageSource is String) {
        // Mobile/desktop - from file path
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          imageSource,
        ));
      } else if (imageSource is List<int>) {
        // Web - from bytes
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          imageSource,
          filename: 'profile.jpg',
          contentType: MediaType('image', 'jpeg'),
        ));
      } else if (imageSource is http.MultipartFile) {
        // Direct multipart file (for web)
        request.files.add(imageSource);
      } else {
        throw Exception('Unsupported image source type');
      }

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to upload image');
      }
    } catch (e) {
      print('Error uploading profile image: $e');
      rethrow;
    }
  }

  // Task endpoints
  static Future<List<dynamic>> getTasks(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tasks'),
      headers: _getAuthHeaders(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  static Future<Map<String, dynamic>> createTask(
      String token, Map<String, dynamic> task) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: _getAuthHeaders(token),
      body: jsonEncode(task),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  // Water tracking endpoints
  static Future<List<dynamic>> getWaterEntries(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/water'),
      headers: _getAuthHeaders(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  static Future<Map<String, dynamic>> addWaterEntry(
      String token, int amount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/water'),
      headers: _getAuthHeaders(token),
      body: jsonEncode({'amount': amount}),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }
}
