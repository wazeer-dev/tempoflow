import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/task_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/icon_catalog.dart';
import '../widgets/productivity_charts.dart';
import '../widgets/task_card.dart';
import '../widgets/task_editor_sheet.dart';

class TasksScreen extends StatefulWidget {
  final AppController controller;

  const TasksScreen({super.key, required this.controller});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _showSearch = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    final name = widget.controller.settings.userName.trim();
    final suffix = name.isNotEmpty ? ', $name' : '';
    if (hour < 12) return 'Good morning$suffix';
    if (hour < 17) return 'Good afternoon$suffix';
    return 'Good evening$suffix';
  }

  void _openSortMenu() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final palette = ctx.palette;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sort Tasks By',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ...TaskSort.values.map((s) {
                  final selected = widget.controller.sort == s;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: Icon(
                      switch (s) {
                        TaskSort.smart => Icons.event_available_rounded,
                        TaskSort.priority => Icons.flag_rounded,
                        TaskSort.newest => Icons.schedule_rounded,
                        TaskSort.duration => Icons.timelapse_rounded,
                      },
                      color: selected ? palette.indigo : palette.textSecondary,
                    ),
                    title: Text(
                      s.label,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? palette.indigo : palette.textPrimary,
                      ),
                    ),
                    trailing: selected
                        ? Icon(Icons.check_rounded, color: palette.indigo)
                        : null,
                    onTap: () {
                      widget.controller.setSort(s);
                      Navigator.of(ctx).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final palette = context.palette;
    final isDark = context.isDark;
    final tasks = c.filteredTasks;

    final todayTotal = c.todayTotalCount;
    final todayDone = c.todayCompletedCount;
    final todayProgress = todayTotal > 0
        ? (todayDone / todayTotal).clamp(0.0, 1.0)
        : (c.completedTodayAnyCount / c.settings.dailyTaskGoal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _greeting(),
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            Text(
              DateFormat('EEEE, MMM d').format(DateTime.now()),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search tasks',
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  c.setSearchQuery('');
                }
              });
            },
            icon: Icon(
              _showSearch ? Icons.search_off_rounded : Icons.search_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Sort tasks',
            onPressed: _openSortMenu,
            icon: const Icon(Icons.sort_rounded),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: c.toggleThemeQuick,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          // Hero summary card with Indigo -> Emerald gradient
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [Color(0xFF312E81), Color(0xFF065F46)]
                    : const [Color(0xFF4F46E5), Color(0xFF059669)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5)
                      .withValues(alpha: isDark ? 0.25 : 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          todayTotal > 0
                              ? 'TODAY · $todayDone OF $todayTotal DONE'
                              : 'DAILY GOAL · ${c.completedTodayAnyCount}/${c.settings.dailyTaskGoal}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        c.pendingCount == 0
                            ? 'All caught up! Nice work.'
                            : '${c.pendingCount} active ${c.pendingCount == 1 ? 'task' : 'tasks'} ahead',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          _heroStat(
                            Icons.timer_outlined,
                            '${c.todayFocusMinutes}m focus',
                          ),
                          _heroStat(
                            Icons.local_fire_department_rounded,
                            '${c.currentStreakDays}d streak',
                          ),
                          if (c.overdueCount > 0)
                            _heroStat(
                              Icons.error_outline_rounded,
                              '${c.overdueCount} overdue',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ProgressRing(
                  progress: todayProgress,
                  size: 76,
                  strokeWidth: 7.5,
                  trackColor: Colors.white.withValues(alpha: 0.22),
                  progressColor: const Color(0xFF6EE7B7),
                  center: Text(
                    '${(todayProgress * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_showSearch) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: c.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search by title, notes, or category...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          c.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Status Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TaskFilter.values.map((f) {
                final selected = c.filter == f;
                final count = switch (f) {
                  TaskFilter.all => c.totalCount,
                  TaskFilter.today => c.todayTotalCount,
                  TaskFilter.upcoming =>
                    c.allTasks.where((t) => t.isUpcoming).length,
                  TaskFilter.overdue => c.overdueCount,
                  TaskFilter.completed => c.completedCount,
                };
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    label: Text('${f.label} ($count)'),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? Colors.white
                          : (f == TaskFilter.overdue && count > 0
                              ? palette.danger
                              : palette.textPrimary),
                    ),
                    selectedColor: f == TaskFilter.overdue
                        ? palette.danger
                        : palette.indigo,
                    backgroundColor: palette.surfaceCard,
                    side: BorderSide(
                      color: selected
                          ? (f == TaskFilter.overdue
                              ? palette.danger
                              : palette.indigo)
                          : palette.borderSubtle,
                    ),
                    onSelected: (_) => c.setFilter(f),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),

          // Category Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _categoryChip(
                  context,
                  label: 'All Categories',
                  icon: Icons.grid_view_rounded,
                  color: palette.indigo,
                  selected: c.selectedCategoryId == null,
                  onTap: () => c.setCategoryFilter(null),
                ),
                ...c.categories.map(
                  (cat) => _categoryChip(
                    context,
                    label: cat.name,
                    icon: IconCatalog.getIcon(cat.iconKey),
                    color: cat.color,
                    selected: c.selectedCategoryId == cat.id,
                    onTap: () => c.setCategoryFilter(
                      c.selectedCategoryId == cat.id ? null : cat.id,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (c.hasSampleTasks) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: palette.indigoContainer,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: palette.indigo.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      size: 18, color: palette.indigo),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Loaded starter tasks so you can explore TempoFlow.',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: c.clearSampleTasks,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Clear',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          if (tasks.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 46, horizontal: 24),
              decoration: BoxDecoration(
                color: palette.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.borderSubtle),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.emeraldContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.task_alt_rounded,
                      size: 38,
                      color: palette.emerald,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    c.searchQuery.isNotEmpty
                        ? 'No matching tasks found'
                        : 'No tasks in this view',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.searchQuery.isNotEmpty
                        ? 'Try a different keyword or reset your filters.'
                        : 'Tap "New Task" below to plan your next priority.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ...tasks.map((task) {
              final category = c.getCategoryById(task.categoryId);
              return TaskCard(
                task: task,
                category: category,
                isTimerLinked: c.linkedTaskId == task.id && c.isTimerActive,
                onToggleComplete: () async {
                  final spawned = await c.toggleTaskComplete(task.id);
                  if (spawned && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Next recurring task scheduled!'),
                      ),
                    );
                  }
                },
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
              );
            }),
        ],
      ),
    );
  }

  Widget _heroStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.9)),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _categoryChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.16)
                : palette.surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : palette.borderSubtle,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: selected ? color : palette.textSecondary),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? color : palette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
