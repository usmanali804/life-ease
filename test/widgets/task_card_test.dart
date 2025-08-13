import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_ease/models/task.dart';
import 'package:life_ease/widgets/task_card.dart';

void main() {
  group('TaskCard Widget Tests', () {
    late Task testTask;

    setUp(() {
      testTask = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        userId: 'user123',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: TaskPriority.high,
      );
    });

    testWidgets('should display task title and description', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskCard(
              task: testTask,
              onToggle: () {},
              onToggleComplete: (bool? value) {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Test Task'), findsOneWidget);
      expect(find.text('Test Description'), findsOneWidget);
    });

    testWidgets('should call onToggle when tapped', (WidgetTester tester) async {
      bool wasTapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskCard(
              task: testTask,
              onToggle: () {
                wasTapped = true;
              },
              onToggleComplete: (bool? value) {},
              onDelete: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TaskCard));
      await tester.pump();

      expect(wasTapped, isTrue);
    });

    testWidgets('should show delete confirmation dialog when swiped', 
        (WidgetTester tester) async {
      bool deleteCalled = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskCard(
              task: testTask,
              onToggle: () {},
              onToggleComplete: (bool? value) {},
              onDelete: () {
                deleteCalled = true;
              },
            ),
          ),
        ),
      );

      // Find the Dismissible widget
      final dismissibleFinder = find.byType(Dismissible);
      expect(dismissibleFinder, findsOneWidget);
      
      // Swipe to dismiss
      await tester.drag(dismissibleFinder, const Offset(-500.0, 0.0));
      await tester.pumpAndSettle();
      
      // Verify the confirmation dialog is shown
      expect(find.text('Delete Task'), findsOneWidget);
      expect(find.text('Are you sure you want to delete this task?'), findsOneWidget);
      
      // Tap delete button
      await tester.tap(find.text('DELETE'));
      await tester.pumpAndSettle();
      
      // Verify onDelete was called
      expect(deleteCalled, isTrue);
    });
  });
}
