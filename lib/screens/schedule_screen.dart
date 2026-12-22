import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/task_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/focus_timer_card.dart';
import '../widgets/task_card.dart';
import '../widgets/task_editor_sheet.dart';

class ScheduleScreen extends StatefulWidget {
  final AppController controller;

  const ScheduleScreen({super.key, required this.controller});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  List<DateTime> _weekDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) => today.add(Duration(days: i)));
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final palette = context.palette;
    final days = _weekDays();
    final dayTasks = c.tasksForDate(_selectedDate);

    final morning = dayTasks
        .where((t) => t.hasDueTime && t.dueHour! < 12)
        .toList();
    final afternoon = dayTasks
        .where((t) => t.hasDueTime && t.dueHour! >= 12 && t.dueHour! < 17)
        .toList();
    final evening = dayTasks
        .where((t) => t.hasDueTime && t.dueHour! >= 17)
        .toList();
    final anytime = dayTasks.where((t) => !t.hasDueTime).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Schedule & Focus',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            Text(
              'Time blocks & Pomodoro sessions',
              style: TextStyle(
                fontSize: 12.5,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Add task on selected date',
            onPressed: () => showTaskEditorSheet(
              context: context,
              controller: c,
              initialDueDate: _selectedDate,
            ),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          FocusTimerCard(controller: c),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy').format(_selectedDate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${dayTasks.length} scheduled',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: palette.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 7-day strip
          Row(
            children: days.map((d) {
              final selected = _sameDay(d, _selectedDate);
              final count = c.tasksForDate(d).length;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: InkWell(
                    onTap: () => setState(() => _selectedDate = d),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? palette.indigo : palette.surfaceCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? palette.indigo
                              : palette.borderSubtle,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('E').format(d).substring(0, 2),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${d.day}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color:
                                  selected ? Colors.white : palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              count.clamp(0, 3),
                              (_) => Container(
                                width: 5,
                                height: 5,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: selected
                                      ? const Color(0xFF6EE7B7)
                                      : palette.emerald,
                                ),
                              ),
                            ),
                          ),
                          if (count == 0) const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          if (dayTasks.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
              decoration: BoxDecoration(
                color: palette.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.borderSubtle),
              ),
              child: Column(
                children: [
                  Icon(Icons.event_available_rounded,
                      size: 36, color: palette.indigo),
                  const SizedBox(height: 10),
                  Text(
                    'Open day on ${DateFormat('EEE, MMM d').format(_selectedDate)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add a time-blocked task to plan your schedule.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => showTaskEditorSheet(
                      context: context,
                      controller: c,
                      initialDueDate: _selectedDate,
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Schedule Task'),
                  ),
                ],
              ),
            )
          else ...[
            if (morning.isNotEmpty)
              _buildSlot(context, 'Morning', Icons.wb_sunny_outlined, morning),
            if (afternoon.isNotEmpty)
              _buildSlot(
                  context, 'Afternoon', Icons.wb_twilight_rounded, afternoon),
            if (evening.isNotEmpty)
              _buildSlot(
                  context, 'Evening', Icons.nights_stay_outlined, evening),
            if (anytime.isNotEmpty)
              _buildSlot(context, 'Anytime', Icons.inbox_outlined, anytime),
          ],
        ],
      ),
    );
  }

  Widget _buildSlot(
    BuildContext context,
    String title,
    IconData icon,
    List<TaskItem> tasks,
  ) {
    final c = widget.controller;
    final palette = context.palette;
    final totalMinutes = tasks.fold(0, (s, t) => s + t.estimatedMinutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 4),
          child: Row(
            children: [
              Icon(icon, size: 17, color: palette.indigo),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${totalMinutes}m planned',
                style: TextStyle(
                  fontSize: 12,
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ...tasks.map(
          (task) => TaskCard(
            task: task,
            category: c.getCategoryById(task.categoryId),
            isTimerLinked: c.linkedTaskId == task.id && c.isTimerActive,
            onToggleComplete: () => c.toggleTaskComplete(task.id),
            onTap: () => showTaskEditorSheet(
              context: context,
              controller: c,
              existingTask: task,
            ),
            onDelete: () async {
              final removed = await c.deleteTask(task.id);
              if (removed != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Deleted "${removed.title}"'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () => c.restoreTask(removed),
                    ),
                  ),
                );
              }
            },
            onStartTimer: () => c.startTimerForTask(task),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
