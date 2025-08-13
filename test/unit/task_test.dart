import 'package:flutter_test/flutter_test.dart';
import 'package:life_ease/models/task.dart';

void main() {
  group('Task Model Tests', () {
    test('should create a task with default values', () {
      final task = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        priority: TaskPriority.medium,
        userId: 'user123',
      );

      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.description, 'Test Description');
      expect(task.completed, false);
      expect(task.dueDate, isNull);
      expect(task.priority, TaskPriority.medium);
    });

    test('should convert task to JSON', () {
      final task = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        priority: TaskPriority.high,
        completed: true,
        userId: 'user123',
      );

      final json = task.toJson();
      
      expect(json['id'], '1');
      expect(json['title'], 'Test Task');
      expect(json['completed'], true);
      expect(json['priority'], 'high');
    });

    test('should create task from JSON', () {
      final json = {
        'id': '1',
        'title': 'Test Task',
        'description': 'Test Description',
        'userId': 'user123',
        'completed': true,
        'priority': 'high',
      };

      final task = Task.fromJson(json);
      
      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.completed, true);
      expect(task.priority, TaskPriority.high);
    });
  });
}
