// ignore_for_file: prefer_interpolation_to_compose_strings

import 'dart:math';
import '../models/task.dart';

class AIPlanningService {
  // Private constructor to prevent instantiation
  AIPlanningService._();
  // Calculate task priority based on due date and other factors
  static TaskPriority calculateTaskPriority({
    required DateTime? dueDate,
    TaskPriority? initialPriority,
    int? estimatedMinutes,
  }) {
    if (initialPriority != null) {
      return initialPriority;
    }

    if (dueDate == null) {
      return TaskPriority.medium;
    }

    final now = DateTime.now();
    final difference = dueDate.difference(now);
    final hoursUntilDue = difference.inHours;

    if (hoursUntilDue <= 24) {
      return TaskPriority.high;
    } else if (hoursUntilDue <= 72) {
      return TaskPriority.medium;
    } else {
      return TaskPriority.low;
    }
  }

  // Suggest the best time to work on a task based on energy level and due date
  static DateTime suggestOptimalTime({
    required Task task,
    required List<Task> existingTasks,
    required List<DateTime> busyTimes,
  }) {
    final now = DateTime.now();
    
    // If task has a due date, start from now until due date
    final endDate = task.dueDate ?? now.add(const Duration(days: 7));
    
    // Find available time slots (simplified - in a real app, you'd check calendar)
    final availableSlots = _findAvailableTimeSlots(now, endDate, busyTimes);
    
    // Sort tasks by priority and due date
    final sortedTasks = List<Task>.from(existingTasks)
      ..add(task)
      ..sort((a, b) {
        final priorityCompare = a.priority.index.compareTo(b.priority.index);
        if (priorityCompare != 0) return priorityCompare;
        
        final aDue = a.dueDate ?? DateTime(2100);
        final bDue = b.dueDate ?? DateTime(2100);
        return aDue.compareTo(bDue);
      });

    // Find the position of our task in the sorted list
    final taskIndex = sortedTasks.indexWhere((t) => t.id == task.id);
    
    // Simple scheduling - in a real app, use a more sophisticated algorithm
    if (availableSlots.isNotEmpty) {
      final slotIndex = min(taskIndex, availableSlots.length - 1);
      return availableSlots[slotIndex];
    }
    
    // Fallback: return due date or a week from now
    return task.dueDate ?? now.add(const Duration(days: 7));
  }

  // Generate a smart task title and description using NLP (placeholder implementation)
  static Future<Map<String, String>> generateTaskDetails(String input) async {
    // In a real implementation, this would call an NLP service
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Simple keyword-based parsing (replace with actual NLP in production)
    final title = input.split('.').first.trim();
    final description = input.length > title.length 
        ? input.substring(title.length).trim() 
        : '';
    
    return {
      'title': title.isNotEmpty ? title : 'New Task',
      'description': description,
    };
  }

  // Estimate task duration based on title and description (placeholder implementation)
  static Duration? estimateTaskDuration(String title, String description) {
    // In a real implementation, this would use ML to estimate time
    final wordCount = (title + ' ' + description).split(' ').length;
    if (wordCount < 5) return const Duration(minutes: 15);
    if (wordCount < 20) return const Duration(minutes: 30);
    return const Duration(hours: 1);
  }

  // Find available time slots (simplified implementation)
  static List<DateTime> _findAvailableTimeSlots(
    DateTime start,
    DateTime end,
    List<DateTime> busyTimes,
  ) {
    final slots = <DateTime>[];
    var current = DateTime(
      start.year,
      start.month,
      start.day,
      max(9, start.hour), // Start from 9 AM or current time
    );

    // Skip weekends
    while (current.weekday >= DateTime.saturday) {
      current = current.add(const Duration(days: 1));
    }

    // Generate slots during working hours (9 AM - 5 PM)
    while (current.isBefore(end)) {
      if (current.hour >= 17) {
        // Move to next day
        current = DateTime(current.year, current.month, current.day + 1, 9, 0);
        continue;
      }

      // Skip if time is in the past
      if (current.isAfter(DateTime.now())) {
        // Skip busy times
        final isBusy = busyTimes.any((busy) => 
          busy.difference(current).inMinutes.abs() < 30);
        
        if (!isBusy) {
          slots.add(DateTime.fromMillisecondsSinceEpoch(current.millisecondsSinceEpoch));
        }
      }
      
      // Move to next 30-minute slot
      current = current.add(const Duration(minutes: 30));
    }

    return slots;
  }

  // Suggest task break down into subtasks
  static List<String> suggestSubtasks(String taskDescription) {
    // In a real implementation, this would use NLP to break down tasks
    if (taskDescription.toLowerCase().contains('project')) {
      return [
        'Research requirements',
        'Create project plan',
        'Implement core features',
        'Testing',
        'Documentation',
      ];
    }
    
    return [
      'Research',
      'First draft',
      'Review',
      'Finalize',
    ];
  }
}
