import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SummarizationService {
  static final SummarizationService _instance = SummarizationService._internal();
  factory SummarizationService() => _instance;
  SummarizationService._internal();

  final String? _apiKey = dotenv.env['OPENAI_API_KEY'];
  static const String _apiUrl = 'https://api.openai.com/v1/chat/completions';

  Future<String> summarizeText(String text, {int maxLength = 200}) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('OpenAI API key not found. Please add it to your .env file.');
    }

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful assistant that summarizes text concisely.'
            },
            {
              'role': 'user',
              'content': 'Please summarize the following text in about $maxLength characters or less:\n\n$text'
            }
          ],
          'temperature': 0.7,
          'max_tokens': 500,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['choices'][0]['message']['content'].trim();
      } else {
        throw Exception('Failed to summarize text: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error during summarization: $e');
    }
  }
}
