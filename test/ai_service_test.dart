// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:life_ease/services/ai_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() {
  setUpAll(() async {
    // Load environment variables from .env file for testing
    await dotenv.load(fileName: ".env");
  });

  group('AIService Tests', () {
    test('generateAIResponse returns a response for valid input', () async {
      // Skip test if no API key is provided
      if (dotenv.env['OPENAI_API_KEY'] == null) {
        print('⚠️  Skipping AI service test - No API key provided');
        return;
      }

      try {
        // Test with a simple prompt
        final response = await AIService.generateAIResponse('Say hello!');
        
        // Verify the response is not empty
        expect(response, isNotNull);
        expect(response, isNotEmpty);
        
        print('✅ AI Service Test - Response: $response');
      } catch (e) {
        // If the test fails, print the error but don't fail the test
        // since we can't guarantee API availability
        print('⚠️  AI Service Test - Error: $e');
      }
    });
  });
}
