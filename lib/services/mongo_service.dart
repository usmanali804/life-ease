import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/history_item.dart';

class MongoService {
  static final MongoService _instance = MongoService._internal();
  factory MongoService() => _instance;
  MongoService._internal();

  final String baseUrl = dotenv.get('MONGODB_API_URL',
      fallback: 'https://378355bf05f6.ngrok-free.app/api');
  final Map<String, String> headers = {
    'Content-Type': 'application/json',
  };

  // Add your API key or token if neededfire
  void setAuthToken(String token) {
    headers['Authorization'] = 'Bearer $token';
  }

  // Get all history items
  Future<List<HistoryItem>> getHistoryItems() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/history'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => HistoryItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load history items');
      }
    } catch (e) {
      throw Exception('Error fetching history: $e');
    }
  }

  // Add a new history item
  Future<HistoryItem> addHistoryItem(HistoryItem item) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/history'),
        headers: headers,
        body: json.encode(item.toJson()),
      );

      if (response.statusCode == 201) {
        return HistoryItem.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to add history item');
      }
    } catch (e) {
      throw Exception('Error adding history item: $e');
    }
  }

  // Update a history item
  Future<HistoryItem> updateHistoryItem(HistoryItem item) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/history/${item.id}'),
        headers: headers,
        body: json.encode(item.toJson()),
      );

      if (response.statusCode == 200) {
        return HistoryItem.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update history item');
      }
    } catch (e) {
      throw Exception('Error updating history item: $e');
    }
  }

  // Delete a history item
  Future<void> deleteHistoryItem(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/history/$id'),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete history item');
      }
    } catch (e) {
      throw Exception('Error deleting history item: $e');
    }
  }
}
