// ignore_for_file: await_only_futures

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_ease/screens/notifications_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:life_ease/providers/task_provider.dart';
import 'package:life_ease/providers/water_provider.dart';
import 'package:life_ease/providers/auth_provider.dart';
import 'package:life_ease/theme/app_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:mockito/mockito.dart';
import '../test_helpers.dart';

// Mock providers
class MockTaskProvider extends Mock implements TaskProvider {}
class MockWaterProvider extends Mock implements WaterProvider {}
class MockAuthProvider extends Mock implements AuthProvider {}

// Helper function to find a Switch by its title text
Future<void> tapSwitch(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// Helper function to get the value of a Switch by its key
bool getSwitchValue(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  final widget = tester.widget<Switch>(finder);
  return widget.value;
}



void main() {
  late MockTaskProvider mockTaskProvider;
  late MockWaterProvider mockWaterProvider;
  late MockAuthProvider mockAuthProvider;
  late SharedPreferences prefs;

  setUp(() async {
    // Set up mock shared preferences
    SharedPreferences.setMockInitialValues({
      'notifications_enabled': true,
      'email_notifications': true,
      'push_notifications': true,
      'in_app_notifications': true,
      'marketing_emails': false,
      'promotional_notifications': false,
      'notification_sound': true,
      'vibration_enabled': true,
    });
    
    // Initialize shared preferences
    prefs = await SharedPreferences.getInstance();
    
    // Initialize mock providers
    mockTaskProvider = MockTaskProvider();
    mockWaterProvider = MockWaterProvider();
    mockAuthProvider = MockAuthProvider();
  });

  testWidgets('NotificationsScreen displays toggles with correct initial values', 
      (WidgetTester tester) async {
    await pumpWidget(
      tester,
      taskProvider: mockTaskProvider,
      waterProvider: mockWaterProvider,
      authProvider: mockAuthProvider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
        ],
        home: const NotificationsScreen(),
      ),
    );
    
    // Wait for the initial build and any animations
    await tester.pumpAndSettle();
    
    // Verify the initial state of the switches
    expect(find.byType(NotificationsScreen), findsOneWidget);
    
    // Check if the main switches are present
    expect(find.text('Email Notifications'), findsOneWidget);
    expect(find.text('Push Notifications'), findsOneWidget);
    expect(find.text('In-App Notifications'), findsOneWidget);
    expect(find.text('Marketing Emails'), findsOneWidget);
    
    // Find switches by their text content
    final switches = find.byType(Switch);
    
    // Verify we have the expected number of switches
    expect(switches, findsNWidgets(8)); // 4 switches * 2 (one in the widget tree, one in the semantic tree)
    
    // Get the actual Switch widgets
    final switchWidgets = tester.widgetList<Switch>(switches).toList();
    
    // The first 4 switches are the ones we care about (the others are in the semantic tree)
    expect(switchWidgets[0].value, isTrue);  // Email
    expect(switchWidgets[2].value, isTrue);  // Push
    expect(switchWidgets[4].value, isTrue);  // In-App
    expect(switchWidgets[6].value, isFalse); // Marketing
  });

  testWidgets('Toggling notifications updates shared preferences', 
      (WidgetTester tester) async {
    await pumpWidget(
      tester,
      taskProvider: mockTaskProvider,
      waterProvider: mockWaterProvider,
      authProvider: mockAuthProvider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
        ],
        home: const NotificationsScreen(),
      ),
    );
    
    // Wait for the initial build
    await tester.pumpAndSettle();
    
    // Find all switches and get the email switch (first one)
    final switches = find.byType(Switch);
    final emailSwitch = switches.first;
    
    // Get the initial value from the switch widget
    final switchWidget = tester.widget<Switch>(emailSwitch);
    final initialValue = switchWidget.value;
    
    // Toggle the email notifications switch
    await tester.tap(emailSwitch);
    await tester.pumpAndSettle();
    
    // Verify the value was toggled in the UI
    final updatedSwitch = tester.widget<Switch>(emailSwitch);
    expect(updatedSwitch.value, !initialValue);
    
    // Verify shared preferences was updated
    expect(await prefs.getBool('email_notifications'), !initialValue);
    
    // Toggle it back
    await tester.tap(emailSwitch);
    await tester.pumpAndSettle();
    
    // Verify the final state
    final finalSwitch = tester.widget<Switch>(emailSwitch);
    expect(finalSwitch.value, initialValue);
    expect(await prefs.getBool('email_notifications'), initialValue);
  });
  
  testWidgets('Notification sound dialog appears when tapped', 
      (WidgetTester tester) async {
    await pumpWidget(
      tester,
      taskProvider: mockTaskProvider,
      waterProvider: mockWaterProvider,
      authProvider: mockAuthProvider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
        ],
        home: const NotificationsScreen(),
      ),
    );
    
    // Wait for the initial build
    await tester.pumpAndSettle();
    
    // Find and tap the notification sound tile
    final soundTileFinder = find.text('Notification Sound');
    await tester.ensureVisible(soundTileFinder);
    await tester.tap(soundTileFinder);
    await tester.pumpAndSettle();
    
    // Verify the dialog is shown with the correct title
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    
    // Find and tap the default sound option
    final defaultSoundFinder = find.text('Default').first;
    await tester.pumpAndSettle();
    await tester.tap(defaultSoundFinder);
    await tester.pumpAndSettle();
    
    // Verify the sound was saved in shared preferences
    // Note: The dialog might still be in the tree during the animation
    // so we use pumpAndSettle to wait for all animations to complete
    await tester.pumpAndSettle();
    
    // Verify the sound was saved
    final savedSound = await prefs.getString('notification_sound_type');
    expect(savedSound, 'Default');
  });
  
  // Add more test cases for:
  // - Notification priority dialog
  // - Different combinations of toggles
  // - Edge cases (e.g., no internet connection)
}
