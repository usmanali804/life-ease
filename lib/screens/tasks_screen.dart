// ignore_for_file: deprecated_member_use, unnecessary_const

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_container.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Use WidgetsBinding to ensure we're not in build phase
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeTasks();
    });
  }

  Future<void> _initializeTasks() async {
    if (!mounted) return;
    
    try {
      await context.read<TaskProvider>().fetchTasks();
      if (!mounted) return;
      
      // Use a microtask to defer the setState until after the current build phase
      await Future.microtask(() {
        if (mounted) {
          setState(() {
            _errorMessage = null;
            _isInitialized = true;
          });
        }
      });
    } catch (e) {
      if (!mounted) return;
      
      // Use a microtask to defer the setState until after the current build phase
      await Future.microtask(() {
        if (mounted) {
          setState(() {
            _errorMessage = 'Failed to load tasks. Please pull down to refresh.';
            _isInitialized = true;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshTasks,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _buildTasksList(context),
            ),
          ],
        ),
      ),
      floatingActionButton: _isInitialized
          ? FloatingActionButton(
              heroTag: 'add_task_fab',
              onPressed: () => _showAddTaskModal(context),
              backgroundColor: AppTheme.primaryBlue,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return GradientContainer(
      colors: const [AppTheme.secondaryBlue, AppTheme.primaryBlue],
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Tasks',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Consumer<TaskProvider>(
                builder: (context, taskProvider, child) {
                  return Text(
                    '${taskProvider.completedCount} of ${taskProvider.totalCount} completed',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              Consumer<TaskProvider>(
                builder: (context, taskProvider, child) {
                  final progress = taskProvider.completionPercentage / 100;
                  return Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTasksList(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    
    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppTheme.errorRed,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.gray600,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeTasks,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (taskProvider.isLoading && taskProvider.tasks.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
        ),
      );
    }

    if (taskProvider.tasks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt_rounded,
              size: 64,
              color: AppTheme.gray400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No tasks yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.gray600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap the + button to add your first task',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.gray500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: taskProvider.tasks.length,
      itemBuilder: (context, index) {
        final task = taskProvider.tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildTaskCard(task),
        );
      },
    );
  }

  Widget _buildTaskCard(Task task) {
    return TaskCard(
      task: task,
      onToggle: () {
        context.read<TaskProvider>().updateTask(
              task.copyWith(completed: !task.completed),
            );
      },
      onDelete: () {
        context.read<TaskProvider>().deleteTask(task.id);
      },
    );
  }

  void _showAddTaskModal(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddEditTaskScreen(),
      ),
    );
  }

  Future<void> _refreshTasks() async {
    try {
      await context.read<TaskProvider>().fetchTasks();
      if (!mounted) return;
      
      setState(() {
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _errorMessage = 'Failed to refresh tasks. Please try again.';
      });
      rethrow;
    }
  }
}