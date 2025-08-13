import 'package:uuid/uuid.dart';

enum TaskPriority { low, medium, high }

enum TaskEnergyLevel { low, medium, high }

enum TaskContext { work, personal, health, learning, other }

class Task {
  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final bool completed;
  final DateTime? dueDate;
  final Duration? estimatedDuration;
  final TaskEnergyLevel? energyLevel;
  final Set<TaskContext> contexts;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userId;

  Task({
    String? id,
    required this.title,
    required this.description,
    required this.priority,
    this.completed = false,
    this.dueDate,
    this.estimatedDuration,
    this.energyLevel,
    Set<TaskContext>? contexts,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.userId,
  })  : id = id ?? const Uuid().v4(),
        contexts = contexts ?? <TaskContext>{},
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskPriority? priority,
    bool? completed,
    DateTime? dueDate,
    Duration? estimatedDuration,
    TaskEnergyLevel? energyLevel,
    Set<TaskContext>? contexts,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
      dueDate: dueDate ?? this.dueDate,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      energyLevel: energyLevel ?? this.energyLevel,
      contexts: contexts ?? this.contexts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.name,
      'completed': completed,
      'dueDate': dueDate?.toIso8601String(),
      'estimatedMinutes': estimatedDuration?.inMinutes,
      'energyLevel': energyLevel?.name,
      'contexts': contexts.map((e) => e.name).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['_id'] ?? json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
      completed: json['completed'] ?? false,
      userId: json['userId'] ?? '',
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      estimatedDuration: json['estimatedMinutes'] != null
          ? Duration(minutes: json['estimatedMinutes'] as int)
          : null,
      energyLevel: json['energyLevel'] != null
          ? TaskEnergyLevel.values.firstWhere(
              (e) => e.name == json['energyLevel'],
              orElse: () => TaskEnergyLevel.medium,
            )
          : null,
      contexts: json['contexts'] != null
          ? (json['contexts'] as List)
              .map((e) => TaskContext.values.firstWhere(
                    (tc) => tc.name == e,
                    orElse: () => TaskContext.other,
                  ))
              .toSet()
          : <TaskContext>{},
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }
}
