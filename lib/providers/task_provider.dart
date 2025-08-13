import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../services/ai_planning_service.dart' as ai;

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;
  
  // Track the last update time for each task to prevent rapid updates
  final Map<String, DateTime> _lastUpdateTimes = {};
  
  // Minimum time between updates for the same task (1 second)
  static const Duration _minUpdateInterval = Duration(seconds: 1);

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Task> get completedTasks => _tasks.where((task) => task.completed).toList();
  List<Task> get pendingTasks => _tasks.where((task) => !task.completed).toList();
  int get completedCount => completedTasks.length;
  int get totalCount => _tasks.length;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  double get completionPercentage => 
      totalCount > 0 ? (completedCount / totalCount) * 100 : 0;

  // Fetch all tasks from the backend
  Future<void> fetchTasks() async {
    _setLoading(true);
    try {
      _tasks = await TaskService.getTasks();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load tasks. Please try again.';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Add a new task with AI enhancements
  Future<void> addTask(Task task) async {
    _setLoading(true);
    try {
      // Enhance task with AI suggestions if needed
      final enhancedTask = await _enhanceTaskWithAI(task);
      
      final newTask = await TaskService.createTask(
        title: enhancedTask.title,
        description: enhancedTask.description,
        priority: enhancedTask.priority,
        dueDate: enhancedTask.dueDate,
        estimatedMinutes: enhancedTask.estimatedDuration?.inMinutes,
        energyLevel: enhancedTask.energyLevel,
        contexts: enhancedTask.contexts.toList(),
      );
      
      _tasks.insert(0, newTask);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add task: ${e.toString()}';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
  
  // Enhance task with AI suggestions
  Future<Task> _enhanceTaskWithAI(Task task) async {
    // Only enhance if the task is new (no ID yet) or explicitly requested
    if (task.id.isNotEmpty && !task.id.startsWith('temp_')) {
      return task;
    }
    
    try {
      // Generate better title/description if needed
      if (task.title.isEmpty || task.description.isEmpty) {
        final details = await ai.AIPlanningService.generateTaskDetails(
          '${task.title} ${task.description}'.trim(),
        );
        task = task.copyWith(
          title: task.title.isNotEmpty ? task.title : details['title'] ?? 'New Task',
          description: task.description.isNotEmpty ? task.description : details['description'] ?? '',
        );
      }
      
      // Estimate duration if not provided
      if (task.estimatedDuration == null) {
        final estimatedDuration = ai.AIPlanningService.estimateTaskDuration(
          task.title,
          task.description,
        );
        if (estimatedDuration != null) {
          task = task.copyWith(estimatedDuration: estimatedDuration);
        }
      }
      
      // Set priority if not provided
      if (task.priority == TaskPriority.medium) {
        final calculatedPriority = ai.AIPlanningService.calculateTaskPriority(
          dueDate: task.dueDate,
          estimatedMinutes: task.estimatedDuration?.inMinutes,
        );
        if (calculatedPriority != task.priority) {
          task = task.copyWith(priority: calculatedPriority);
        }
      }
      
      return task;
    } catch (e) {
      debugPrint('AI enhancement failed: $e');
      return task; // Return original task if AI enhancement fails
    }
  }

  // Toggle task completion status with debouncing
  Future<void> toggleTask(String id) async {
    final now = DateTime.now();
    final lastUpdate = _lastUpdateTimes[id];
    
    // Skip if we've updated this task too recently
    if (lastUpdate != null && now.difference(lastUpdate) < _minUpdateInterval) {
      return;
    }
    
    _lastUpdateTimes[id] = now;
    
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;

    final task = _tasks[index];
    final newCompleted = !task.completed;
    
    // Optimistically update UI
    _tasks[index] = task.copyWith(completed: newCompleted);
    notifyListeners();

    try {
      await TaskService.toggleTask(id);
      _error = null;
    } catch (e) {
      // Revert on error
      _tasks[index] = task;
      _error = 'Failed to update task status. Please try again.';
      notifyListeners();
      rethrow;
    } finally {
      // Clean up the update time after a delay
      Future.delayed(_minUpdateInterval, () {
        _lastUpdateTimes.remove(id);
      });
    }
  }

  // Delete a task
  Future<void> deleteTask(String id) async {
    final task = _tasks.firstWhere((task) => task.id == id);
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();

    try {
      await TaskService.deleteTask(id);
      _error = null;
    } catch (e) {
      // Revert on error
      _tasks.add(task);
      _error = 'Failed to delete task. Please try again.';
      notifyListeners();
      rethrow;
    }
  }

  // Update a task with debouncing
  Future<void> updateTask(Task updatedTask) async {
    final now = DateTime.now();
    final lastUpdate = _lastUpdateTimes[updatedTask.id];
    
    // Skip if we've updated this task too recently
    if (lastUpdate != null && now.difference(lastUpdate) < _minUpdateInterval) {
      return;
    }
    
    _lastUpdateTimes[updatedTask.id] = now;
    
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index == -1) return;

    final task = _tasks[index];
    
    // Optimistically update UI
    _tasks[index] = updatedTask;
    notifyListeners();

    try {
      await TaskService.updateTask(updatedTask);
      _error = null;
    } catch (e) {
      // Revert on error
      _tasks[index] = task;
      _error = 'Failed to update task. Please try again.';
      notifyListeners();
      rethrow;
    } finally {
      // Clean up the update time after a delay
      Future.delayed(_minUpdateInterval, () {
        _lastUpdateTimes.remove(updatedTask.id);
      });
    }
  }

  // Get task statistics
  Future<Map<String, dynamic>> getTaskStats() async {
    try {
      return await TaskService.getTaskStats();
    } catch (e) {
      _error = 'Failed to load task statistics.';
      rethrow;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}