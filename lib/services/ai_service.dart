import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AIService {
  static final String? _apiKey = dotenv.env['OPENAI_API_KEY'];
  static const String _endpoint = 'https://api.openai.com/v1/chat/completions';

  static Future<String> generateAIResponse(String prompt) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('OpenAI API key not found. Please add it to your .env file.');
    }

    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content": "You are a helpful assistant that analyzes and summarizes text. Provide clear, concise, and accurate summaries or answers based on the given text."
            },
            {"role": "user", "content": prompt}
          ],
          "temperature": 0.7,
          "max_tokens": 500,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Failed to generate AI response: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      return 'Error analyzing text with AI: $e';
    }
  }

  static Future<String> analyzeText(String text, {String? customPrompt}) async {
    final prompt = customPrompt ?? "Please analyze and summarize the following text in a clear and concise way:\n\n$text";
    return await generateAIResponse(prompt);
  }
}
