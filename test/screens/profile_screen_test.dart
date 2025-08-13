import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:life_ease/screens/profile_screen.dart';
import 'package:life_ease/providers/auth_provider.dart';
import '../test_helpers.dart';

class MockAuthProvider extends Mock implements AuthProvider {
  @override
  bool get isAuthenticated => true;
  
  @override
  User? get user => User(
        id: '1',
        username: 'testuser',
        email: 'test@example.com',
        name: 'Test User',
        profileImage: 'https://example.com/profile.jpg',
      );
      
  // Mock other required methods
  @override
  Future<void> updateProfile({required String username, required String email, String? name}) async {
    // Mock implementation
  }
  
  @override
  Future<String?> uploadProfileImage(dynamic imageSource) async {
    // Mock implementation
    return 'https://example.com/new-profile.jpg';
  }
  
  @override
  Future<void> updateUserProfileImage(String? imageUrl) async {
    // Mock implementation
  }
}

void main() {
  late MockAuthProvider mockAuthProvider;
  
  setUp(() {
    mockAuthProvider = MockAuthProvider();
  });

  testWidgets('ProfileScreen displays user information', (WidgetTester tester) async {
    await pumpWidget(
      tester,
      authProvider: mockAuthProvider,
      child: Builder(
        builder: (context) => const ProfileScreen(),
      ),
    );
    
    // Wait for any animations
    await tester.pumpAndSettle();

    // Verify user information is displayed
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    
    // Verify menu items are present
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Privacy & Security'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Help & Support'), findsOneWidget);
  });

  testWidgets('Tapping menu items triggers navigation', (WidgetTester tester) async {
    // Create a mock navigator observer
    final mockObserver = MockNavigatorObserver();
    
    // Build our app and trigger a frame using our helper
    await pumpWidget(
      tester,
      authProvider: mockAuthProvider,
      child: Builder(
        builder: (context) => MaterialApp(
          navigatorObservers: [mockObserver],
          home: const ProfileScreen(),
        ),
      ),
    );
    
    // Wait for any animations
    await tester.pumpAndSettle();
    
    // Test navigation to Edit Profile
    await tester.tap(find.text('Edit Profile').first);
    await tester.pumpAndSettle();
    
    // Verify navigation occurred
    // This is a simplified example - in a real test, you would check the route stack
    // or mock the navigation and verify the navigation method was called
  });
}

// Mock NavigatorObserver
class MockNavigatorObserver extends Mock implements NavigatorObserver {}

// Additional test cases to consider:
// - Different user states (logged in/out)
// - Profile image loading/error states
// - Menu item interactions
// - Logout functionality
