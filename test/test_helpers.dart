// ignore_for_file: override_on_non_overriding_member

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:life_ease/providers/task_provider.dart';
import 'package:life_ease/providers/water_provider.dart';
import 'package:life_ease/providers/auth_provider.dart';

/// A simple test helper to pump a widget with MaterialApp and required providers
Future<void> pumpWidget(
  WidgetTester tester, {
  required Widget child,
  TaskProvider? taskProvider,
  WaterProvider? waterProvider,
  AuthProvider? authProvider,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<TaskProvider>(
          create: (_) => taskProvider ?? TaskProvider(),
        ),
        ChangeNotifierProvider<WaterProvider>(
          create: (_) => waterProvider ?? WaterProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A simple navigator observer for testing
class TestNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> history = [];
  final List<String> routeNames = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    history.add(route);
    if (route.settings.name != null) {
      routeNames.add(route.settings.name!);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (history.isNotEmpty) {
      history.removeLast();
    }
    if (route.settings.name != null && routeNames.isNotEmpty) {
      routeNames.removeLast();
    }
  }

  void reset() {
    history.clear();
    routeNames.clear();
  }
}

/// Helper to create a mock HTTP response
Map<String, dynamic> createMockResponse({
  dynamic data,
  int statusCode = 200,
  String message = 'Success',
}) {
  return {
    'status': statusCode < 400 ? 'success' : 'error',
    'message': message,
    'data': data,
  };
}

/// Helper to create a mock error response
Map<String, dynamic> createMockErrorResponse({
  String message = 'An error occurred',
  int statusCode = 500,
}) {
  return {
    'status': 'error',
    'message': message,
    'code': statusCode,
  };
}

/// A simple in-memory implementation of SharedPreferences for testing
class InMemorySharedPreferences implements SharedPreferences {
  final Map<String, dynamic> _storage = {};

  @override
  Future<bool> setString(String key, String value) async {
    _storage[key] = value;
    return true;
  }

  @override
  String? getString(String key) => _storage[key] as String?;

  @override
  Future<bool> setBool(String key, bool value) async {
    _storage[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _storage[key] as bool?;

  @override
  Future<bool> remove(String key) async {
    _storage.remove(key);
    return true;
  }

  @override
  Set<String> getKeys() => _storage.keys.toSet();

  @override
  Future<bool> clear() async {
    _storage.clear();
    return true;
  }

  // Implement other required methods with default return values
  @override
  bool containsKey(String key) => _storage.containsKey(key);

  @override
  dynamic get(String key) => _storage[key];

  // Non-standard method - commenting out
  // bool? getBoolFailsafe(String key) => getBool(key);

  @override
  double? getDouble(String key) => _storage[key] as double?;

  @override
  int? getInt(String key) => _storage[key] as int?;

  @override
  Set<String>? getKeysWithPrefix(String prefix) {
    return _storage.keys.where((key) => key.startsWith(prefix)).toSet();
  }

  // Commenting out non-standard method
  // String? getStringFailsafe(String key) => getString(key);

  @override
  List<String>? getStringList(String key) => _storage[key] as List<String>?;

  @override
  Future<void> reload() async {}

  @override
  Future<bool> setDouble(String key, double value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> commit() async {
    // This method is deprecated in the interface but still needs to be implemented
    return true;
  }
}

/// Pumps the widget tree and waits for animations to complete
Future<void> pumpAndSettle(WidgetTester tester) async {
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 5),
  );
}
