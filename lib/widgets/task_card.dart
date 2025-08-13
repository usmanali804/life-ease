// ignore_for_file: deprecated_member_use, unnecessary_to_list_in_spreads, unused_import

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;
  final ValueChanged<bool?>? onToggleComplete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    this.onDelete,
    this.onToggleComplete,
  });


  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  // Track the last toggle time to prevent rapid toggles
  DateTime? _lastToggleTime;

  @override
  Widget build(BuildContext context) {
    final card = MouseRegion(
      // Remove hover toggle to prevent accidental toggles
      child: GestureDetector(
        onTap: () {
          final now = DateTime.now();
          // Prevent multiple toggles within 1 second
          if (_lastToggleTime == null || 
              now.difference(_lastToggleTime!) > const Duration(seconds: 1)) {
            _lastToggleTime = now;
            widget.onToggle();
          }
        },
        // Remove right-click toggle to prevent accidental toggles
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildCardContent(),
        ),
      ),
    );

    if (widget.onDelete == null) return card;

    return Dismissible(
      key: Key('task_${widget.task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.errorRed.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete_forever,
          color: AppTheme.errorRed,
          size: 24,
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          return await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Delete Task'),
              content: const Text('Are you sure you want to delete this task?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('CANCEL'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.errorRed,
                  ),
                  child: const Text('DELETE'),
                ),
              ],
            ),
          );
        }
        return false;
      },
      onDismissed: (_) => widget.onDelete?.call(),
      child: card,
    );
  }

  Widget _buildCardContent() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCompletionIndicator(),
          const SizedBox(width: 16),
          Expanded(
            child: _buildTaskDetails(),
          ),
          if (widget.task.priority != TaskPriority.medium) ...[
            const SizedBox(width: 8),
            _buildPriorityIndicator(),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletionIndicator() {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: widget.task.completed ? AppTheme.successGreen : Colors.transparent,
        border: Border.all(
          color: widget.task.completed ? AppTheme.successGreen : AppTheme.gray300,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: widget.task.completed
          ? const Icon(
              Icons.check,
              color: Colors.white,
              size: 16,
            )
          : null,
    );
  }

  Widget _buildInfoChip(IconData icon, String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? Colors.grey).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: (color ?? Colors.grey).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color ?? Colors.grey),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color ?? Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getEnergyLevelColor(TaskEnergyLevel level) {
    switch (level) {
      case TaskEnergyLevel.low:
        return Colors.blue;
      case TaskEnergyLevel.medium:
        return Colors.orange;
      case TaskEnergyLevel.high:
        return Colors.red;
    }
  }

  Widget _buildEnergyLevelChip(TaskEnergyLevel level) {
    final color = _getEnergyLevelColor(level);
    return _buildInfoChip(
      Icons.bolt,
      level.toString().split('.').last,
      color: color,
    );
  }

  Widget _buildContextChip(TaskContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Text(
        context.name.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          color: Colors.blue,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTaskDetails() {
    final List<Widget> children = [
      Text(
        widget.task.title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: widget.task.completed ? AppTheme.gray600 : AppTheme.gray800,
          decoration: widget.task.completed ? TextDecoration.lineThrough : null,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      if (widget.task.description.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(
          widget.task.description,
          style: TextStyle(
            fontSize: 14,
            color: widget.task.completed ? AppTheme.gray500 : AppTheme.gray600,
            decoration: widget.task.completed ? TextDecoration.lineThrough : null,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
      if (widget.task.dueDate != null || widget.task.estimatedDuration != null || widget.task.energyLevel != null || widget.task.contexts.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (widget.task.dueDate != null)
                _buildInfoChip(
                  Icons.calendar_today,
                  '${widget.task.dueDate!.day}/${widget.task.dueDate!.month}/${widget.task.dueDate!.year}',
                  color: widget.task.dueDate!.isBefore(DateTime.now()) ? Colors.red : null,
                ),
              if (widget.task.estimatedDuration != null)
                _buildInfoChip(
                  Icons.timer,
                  '${widget.task.estimatedDuration!.inMinutes}m',
                ),
              if (widget.task.energyLevel != null)
                _buildEnergyLevelChip(widget.task.energyLevel!),
              ...widget.task.contexts.map((ctx) => _buildContextChip(ctx)).toList(),
            ],
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _buildPriorityIndicator() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: _getPriorityColor(widget.task.priority).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        _getPriorityIcon(widget.task.priority),
        color: _getPriorityColor(widget.task.priority),
        size: 16,
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppTheme.errorRed;
      case TaskPriority.medium:
        return AppTheme.warningAmber;
      case TaskPriority.low:
        return AppTheme.successGreen;
    }
  }

  IconData _getPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Icons.priority_high_rounded;
      case TaskPriority.medium:
        return Icons.schedule_rounded;
      case TaskPriority.low:
        return Icons.check_circle_outline_rounded;
    }
  }
}