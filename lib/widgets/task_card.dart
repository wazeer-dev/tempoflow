import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/task_models.dart';
import '../theme/app_theme.dart';
import '../utils/icon_catalog.dart';

class TaskCard extends StatelessWidget {
  final TaskItem task;
  final TaskCategory category;
  final VoidCallback onToggleComplete;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onStartTimer;
  final bool isTimerLinked;

  const TaskCard({
    super.key,
    required this.task,
    required this.category,
    required this.onToggleComplete,
    required this.onTap,
    required this.onDelete,
    required this.onStartTimer,
    this.isTimerLinked = false,
  });

  String _formatDue(TaskItem t) {
    final due = t.dueDate;
    if (due == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final diff = dueDay.difference(today).inDays;

    String dateLabel;
    if (diff == 0) {
      dateLabel = 'Today';
    } else if (diff == 1) {
      dateLabel = 'Tomorrow';
    } else if (diff == -1) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = DateFormat('MMM d').format(due);
    }

    if (t.hasDueTime) {
      final dt = DateTime(due.year, due.month, due.day, t.dueHour!, t.dueMinute!);
      return '$dateLabel · ${DateFormat('h:mm a').format(dt)}';
    }
    return dateLabel;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isOverdue = task.isOverdue;
    final priorityColor = task.priority.color;
    final dueText = _formatDue(task);

    return Dismissible(
      key: ValueKey('dismiss_${task.id}'),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: palette.emerald,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(
              task.isCompleted ? Icons.undo_rounded : Icons.check_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              task.isCompleted ? 'Mark active' : 'Complete',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: palette.danger,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerRight,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.delete_outline_rounded, color: Colors.white),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onToggleComplete();
          return false;
        }
        return true;
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          onDelete();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: palette.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isTimerLinked
                ? palette.emerald
                : (isOverdue
                    ? palette.danger.withValues(alpha: 0.45)
                    : palette.borderSubtle),
            width: isTimerLinked ? 1.6 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left priority accent bar
                    Container(
                      width: 4.5,
                      color: task.isCompleted
                          ? palette.emerald.withValues(alpha: 0.45)
                          : priorityColor,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 13, 12, 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Animated completion checkbox
                            GestureDetector(
                              onTap: onToggleComplete,
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 1, right: 12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: task.isCompleted
                                        ? palette.emerald
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: task.isCompleted
                                          ? palette.emerald
                                          : priorityColor,
                                      width: 2,
                                    ),
                                  ),
                                  child: task.isCompleted
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          task.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: task.isCompleted
                                                ? palette.textSecondary
                                                : palette.textPrimary,
                                            decoration: task.isCompleted
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                      if (!task.isCompleted)
                                        IconButton(
                                          tooltip: 'Start focus timer',
                                          onPressed: onStartTimer,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.all(4),
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                          style: IconButton.styleFrom(
                                            backgroundColor: isTimerLinked
                                                ? palette.emeraldContainer
                                                : palette.indigoContainer,
                                          ),
                                          icon: Icon(
                                            isTimerLinked
                                                ? Icons.timer_rounded
                                                : Icons.play_arrow_rounded,
                                            size: 18,
                                            color: isTimerLinked
                                                ? palette.emerald
                                                : palette.indigo,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (task.notes.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      task.notes,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 9),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      // Category chip
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: category.color
                                              .withValues(alpha: 0.13),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              IconCatalog.getIcon(
                                                category.iconKey,
                                              ),
                                              size: 12,
                                              color: category.color,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              category.name,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: category.color,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Priority chip
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: priorityColor
                                              .withValues(alpha: 0.11),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              task.priority.icon,
                                              size: 12,
                                              color: priorityColor,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              task.priority.label,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: priorityColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Due date chip
                                      if (dueText.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isOverdue
                                                ? palette.dangerContainer
                                                : (task.isDueToday
                                                    ? palette.indigoContainer
                                                    : palette.surfaceSubtle),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                isOverdue
                                                    ? Icons.error_outline_rounded
                                                    : Icons.calendar_today_rounded,
                                                size: 11,
                                                color: isOverdue
                                                    ? palette.danger
                                                    : (task.isDueToday
                                                        ? palette.indigo
                                                        : palette.textSecondary),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                dueText,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: isOverdue
                                                      ? palette.danger
                                                      : (task.isDueToday
                                                          ? palette.indigo
                                                          : palette.textSecondary),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      // Tracked / Estimated time
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.surfaceSubtle,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.schedule_rounded,
                                              size: 11,
                                              color: task.trackedMinutes > 0
                                                  ? palette.emerald
                                                  : palette.textSecondary,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              task.trackedMinutes > 0
                                                  ? '${task.trackedMinutes}m / ${task.estimatedMinutes}m'
                                                  : '${task.estimatedMinutes}m',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: task.trackedMinutes > 0
                                                    ? palette.emerald
                                                    : palette.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (task.recurrence != RecurrenceType.none)
                                        Icon(
                                          Icons.repeat_rounded,
                                          size: 14,
                                          color: palette.indigo,
                                        ),
                                    ],
                                  ),
                                  if (task.subtasks.isNotEmpty) ...[
                                    const SizedBox(height: 9),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: task.subtaskProgress,
                                              minHeight: 5,
                                              backgroundColor:
                                                  palette.surfaceSubtle,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                task.completedSubtasks ==
                                                        task.subtasks.length
                                                    ? palette.emerald
                                                    : palette.indigo,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${task.completedSubtasks}/${task.subtasks.length}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
