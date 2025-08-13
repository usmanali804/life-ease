// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import 'api_service.dart';

class TaskService {
  static const String basePath = '/tasks';

  // Get all tasks with optional filters
  static Future<List<Task>> getTasks({
    bool? completed,
    TaskPriority? priority,
    String? search,
    String sort = 'newest',
  }) async {
    try {
      final uri = Uri.parse('${ApiService.baseUrl}$basePath').replace(
        queryParameters: {
          if (completed != null) 'completed': completed.toString(),
          if (priority != null) 'priority': priority.name,
          if (search != null && search.isNotEmpty) 'search': search,
          'sort': sort,
        },
      );

      final response = await http.get(uri);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List<dynamic> tasksJson = data['data'] ?? [];
          return tasksJson.map((json) => Task.fromJson(json)).toList();
        }
      }
      throw Exception('Failed to load tasks');
    } catch (e) {
      rethrow;
    }
  }

  // Get task statistics
  static Future<Map<String, dynamic>> getTaskStats() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}$basePath/stats'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'] ?? {};
        }
      }
      throw Exception('Failed to load task statistics');
    } catch (e) {
      rethrow;
    }
  }

  // Create a new task with AI planning features
  static Future<Task> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    DateTime? dueDate,
    int? estimatedMinutes,
    TaskEnergyLevel? energyLevel,
    List<TaskContext> contexts = const [],
  }) async {
    // Log task creation details in debug mode
    assert(() {
      print('Creating task with AI features');
      print('Title: $title');
      print('Description: $description');
      print('Priority: $priority');
      print('Due date: $dueDate');
      print('Estimated minutes: $estimatedMinutes');
      print('Energy level: $energyLevel');
      print('Contexts: ${contexts.map((e) => e.name).toList()}');
      return true;
    }());
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}$basePath'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'description': description,
          'priority': priority.name,
          'completed': false,
          if (dueDate != null) 'dueDate': dueDate.toIso8601String(),
          if (estimatedMinutes != null) 'estimatedMinutes': estimatedMinutes,
          if (energyLevel != null) 'energyLevel': energyLevel.name,
          'contexts': contexts.map((e) => e.name).toList(),
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return Task.fromJson(data['data']);
        }
      }
      throw Exception('Failed to create task');
    } catch (e) {
      rethrow;
    }
  }

  // Update a task with retry logic
  static Future<Task> updateTask(Task task, {int maxRetries = 2}) async {
    int attempt = 0;
    const Duration initialDelay = Duration(milliseconds: 500);
    
    while (true) {
      try {
        final response = await http.put(
          Uri.parse('${ApiService.baseUrl}$basePath/${task.id}'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'title': task.title,
            'description': task.description,
            'priority': task.priority.name,
            'completed': task.completed,
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['success'] == true) {
            return Task.fromJson(data['data']);
          }
        } else if (response.statusCode == 429) {
          // If rate limited, wait and retry
          if (attempt < maxRetries) {
            await Future.delayed(initialDelay * (attempt + 1));
            attempt++;
            continue;
          }
        }
        throw Exception('Failed to update task: ${response.statusCode}');
      } catch (e) {
        if (attempt >= maxRetries) rethrow;
        await Future.delayed(initialDelay * (attempt + 1));
        attempt++;
      }
    }
  }

  // Toggle task completion status with retry logic
  static Future<Task> toggleTask(String taskId, {int maxRetries = 2}) async {
    int attempt = 0;
    const Duration initialDelay = Duration(milliseconds: 500);
    
    while (true) {
      try {
        final response = await http.patch(
          Uri.parse('${ApiService.baseUrl}$basePath/$taskId/toggle'),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['success'] == true) {
            return Task.fromJson(data['data']);
          }
        } else if (response.statusCode == 429) {
          // If rate limited, wait and retry
          if (attempt < maxRetries) {
            await Future.delayed(initialDelay * (attempt + 1));
            attempt++;
            continue;
          }
        }
        throw Exception('Failed to toggle task status: ${response.statusCode}');
      } catch (e) {
        if (attempt >= maxRetries) rethrow;
        await Future.delayed(initialDelay * (attempt + 1));
        attempt++;
      }
    }
  }

  // Delete a task
  static Future<void> deleteTask(String taskId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiService.baseUrl}$basePath/$taskId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete task');
      }
    } catch (e) {
      rethrow;
    }
  }
}
