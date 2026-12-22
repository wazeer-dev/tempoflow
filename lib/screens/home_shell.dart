import 'package:material_ui/material_ui.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/task_editor_sheet.dart';
import 'insights_screen.dart';
import 'schedule_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';

class HomeShell extends StatelessWidget {
  final AppController controller;

  const HomeShell({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final palette = context.palette;

    // Show completion toast if a timer ended automatically
    final msg = c.lastCompletedTimerMessage;
    if (msg != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        c.clearTimerMessage();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
        }
      });
    }

    final pages = [
      TasksScreen(controller: c),
      ScheduleScreen(controller: c),
      InsightsScreen(controller: c),
      SettingsScreen(controller: c),
    ];

    final showFab = c.activeTabIndex == 0 || c.activeTabIndex == 1;
    final showMiniTimer = c.isTimerActive && c.activeTabIndex != 1;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: c.activeTabIndex,
              children: pages,
            ),
          ),
          if (showMiniTimer)
            Material(
              color: c.isBreakMode ? palette.emerald : palette.indigo,
              child: InkWell(
                onTap: () => c.setTab(1),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.timer_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          c.linkedTask?.title ??
                              (c.isBreakMode ? 'Break Timer' : 'Focus Session'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        c.formattedTimer,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 32, minHeight: 32),
                        onPressed: c.startOrPauseTimer,
                        icon: Icon(
                          c.timerRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () =>
                  showTaskEditorSheet(context: context, controller: c),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'New Task',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: c.activeTabIndex,
        onDestinationSelected: c.setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box_rounded),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
