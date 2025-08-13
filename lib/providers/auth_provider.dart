// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class User {
  final String id;
  final String username;
  final String email;
  final String? name;
  final String? profileImage;
  final String? createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.name,
    this.profileImage,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'],
      username: json['username'],
      email: json['email'],
      name: json['name'],
      profileImage: json['profileImage'],
      createdAt: json['createdAt'],
    );
  }
  
  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'name': name,
        'profileImage': profileImage,
        'createdAt': createdAt,
      };
}

class AuthProvider extends ChangeNotifier {
  String? _token;
  bool _isLoading = false;
  bool _rememberMe = false;
  User? _user;

  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  bool get rememberMe => _rememberMe;
  User? get user => _user;

  AuthProvider() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _rememberMe = prefs.getBool('rememberMe') ?? false;

    if (_token != null) {
      try {
        final userData = await ApiService.getProfile(_token!);
        _user = User.fromJson(userData);
        
        // Save the user data to shared preferences for offline access
        await prefs.setString('user', jsonEncode(_user?.toJson()));
      } catch (e) {
        print('Error loading profile: $e');
        // Try to load from cache if online fetch fails
        final userJson = prefs.getString('user');
        if (userJson != null) {
          try {
            _user = User.fromJson(jsonDecode(userJson));
          } catch (e) {
            print('Error parsing cached user data: $e');
          }
        }
        
        // If we couldn't load the profile, clear the token
        if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
          _token = null;
          await prefs.remove('token');
        }
      }
    }

    notifyListeners();
  }

  Future<void> login(String email, String password,
      {bool rememberMe = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);
      _token = response['token'];
      _user = User.fromJson(response); // Response is the user object
      _rememberMe = rememberMe;

      final prefs = await SharedPreferences.getInstance();
      if (rememberMe) {
        await prefs.setString('token', _token!);
        await prefs.setBool('rememberMe', true);
      } else {
        await prefs.remove('token');
        await prefs.setBool('rememberMe', false);
      }
      
      // Save user data to shared preferences
      await prefs.setString('user', jsonEncode(_user?.toJson()));

      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Validate username length
    if (name.trim().length < 3) {
      _isLoading = false;
      notifyListeners();
      throw Exception('Username must be at least 3 characters long');
    }

    try {
      final response = await ApiService.register(name, email, password);
      _token = response['token'];
      _user = User.fromJson(response['user']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      await prefs.setBool('rememberMe', false);

      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_token != null) {
        await ApiService.logout(_token!);
      }
    } finally {
      _token = null;
      _user = null;
      _rememberMe = false;
      _isLoading = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.setBool('rememberMe', false);

      notifyListeners();
    }
  }

  Future<void> refreshToken() async {
    if (_token == null) return;

    try {
      final response = await ApiService.getProfile(_token!);
      _token = response['token'];
      _user = User.fromJson(response['user']);

      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString('token', _token!);
      }

      notifyListeners();
    } catch (e) {
      // If token refresh fails, log out the user
      await logout();
    }
  }

  Future<void> updateProfile({
    required String username,
    required String email,
    String? name,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.updateProfile(
        _token!,
        {
          'username': username,
          'email': email,
          if (name != null) 'name': name,
        },
      );

      _user = User.fromJson(response);
      notifyListeners();
      return;
    } catch (e) {
      print('Error in updateProfile: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> uploadProfileImage(dynamic imageSource) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await ApiService.uploadProfileImage(_token!, imageSource);
      
      // Update user data with new profile image
      if (_user != null) {
        _user = User.fromJson({
          ..._user!.toJson(),
          'profileImage': response['profileImage'],
        });
      }
      
      notifyListeners();
      return response['profileImage'];
    } catch (e) {
      print('Error uploading profile image: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user's profile image URL
  void updateUserProfileImage(String? imageUrl) {
    if (_user != null) {
      _user = User.fromJson({
        ..._user!.toJson(),
        'profileImage': imageUrl,
      });
      notifyListeners();
    }
  }
}
