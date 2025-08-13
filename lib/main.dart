/// Main entry point for the Life Ease application.
/// 
/// This file contains the root widget and application configuration
/// including theme, routing, and state management setup.

// ignore_for_file: dangling_library_doc_comments

// Flutter and third-party imports
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

// Application imports
import 'providers/task_provider.dart';
import 'providers/water_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/app_state_provider.dart';
import 'providers/speech_provider.dart';
import 'providers/ocr_provider.dart';
import 'providers/ocr_setting_provider.dart' show SettingsProvider;
import 'providers/history_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/register_screen.dart';
import 'theme/app_theme.dart';

/// Main entry point for the application.
/// 
/// Initializes essential services and runs the app.
/// Loads environment variables and ensures Flutter bindings are initialized.
@pragma('vm:entry-point')
Future<void> main() async {
  // Ensure Flutter binding is initialized before any async operations
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize web-specific configurations if running on web
  if (kIsWeb) {
    // Add any web-specific initializations here
  }
  
  // Load environment variables from .env file
  try {
    await dotenv.load(fileName: ".env");
    if (kDebugMode) {
      print('✅ Environment variables loaded successfully');
    }
  } catch (e) {
    if (kDebugMode) {
      print('❌ Error loading .env file: $e');
    }
  }
  
  // Start the application
  runApp(const LifeEaseApp());
}

/// Root widget of the application.
/// 
/// Configures the app's theme, routes, and state management providers.
class LifeEaseApp extends StatelessWidget {
  /// Creates a [LifeEaseApp] instance.
  const LifeEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Configure system UI overlay style for consistent look across platforms
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Set up application-wide state management using Provider
    return MultiProvider(
      providers: [
        // App state
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        
        // Task management state
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        
        // Water intake tracking state
        ChangeNotifierProvider(create: (_) => WaterProvider()),
        
        // Authentication state
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // Speech recognition state
        ChangeNotifierProvider(create: (_) => SpeechProvider()),
        
        // OCR functionality state
        ChangeNotifierProvider(create: (_) => OCRProvider()),
        
        // OCR settings state
        ChangeNotifierProvider<SettingsProvider>(
          create: (context) {
            // Initialize with default values first
            final settings = SettingsProvider(SharedPreferences.getInstance());
            // Then load the actual settings
            settings.loadSettings();
            return settings;
          },
        ),
        
        // History management state
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: MaterialApp(
        title: 'Life Ease',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        
        // Application routing configuration
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/main': (context) => const MainScreen(),
        },
      ),
    );
  }
}
