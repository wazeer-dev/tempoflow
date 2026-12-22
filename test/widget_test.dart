import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tempoflow/main.dart';
import 'package:tempoflow/models/task_models.dart';
import 'package:tempoflow/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AppController seeds sample data and supports full task lifecycle', () async {
    final controller = AppController();
    await controller.init();

    expect(controller.isLoaded, isTrue);
    expect(controller.totalCount, greaterThan(0));
    final initialCount = controller.totalCount;

    await controller.addTask(
      title: 'Prepare sprint demo',
      notes: 'Include APK build overview',
      categoryId: 'work',
      priority: TaskPriority.high,
      dueDate: DateTime.now(),
      dueHour: 14,
      dueMinute: 30,
      estimatedMinutes: 45,
      recurrence: RecurrenceType.daily,
      subtasks: const [
        SubTask(id: 'sub-1', title: 'Test app flows'),
      ],
    );

    expect(controller.totalCount, equals(initialCount + 1));
    final added = controller.allTasks.first;
    expect(added.title, 'Prepare sprint demo');
    expect(added.priority, TaskPriority.high);

    await controller.toggleSubtask(added.id, 'sub-1');
    expect(controller.allTasks.first.completedSubtasks, 1);

    // Completing a daily recurring task spawns tomorrow's occurrence
    final spawned = await controller.toggleTaskComplete(added.id);
    expect(spawned, isTrue);
    expect(controller.totalCount, equals(initialCount + 2));

    // Export and re-import JSON backup
    final backup = controller.exportJson();
    await controller.resetAllData();
    expect(controller.totalCount, 0);

    final importedCount = await controller.importJson(backup);
    expect(importedCount, equals(initialCount + 2));

    controller.dispose();
  });

  testWidgets('TempoFlow renders tasks tab, switches tabs, and opens editor',
      (WidgetTester tester) async {
    final controller = AppController();
    await controller.init();

    await tester.pumpWidget(TempoFlowApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Tasks'), findsWidgets);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('New Task'), findsOneWidget);

    // Switch to Schedule tab and check Focus Timer card
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule & Focus'), findsOneWidget);
    expect(find.text('Focus Timer'), findsOneWidget);

    // Switch to Insights tab
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 Days'), findsOneWidget);

    // Switch to Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Theme Mode'), findsOneWidget);

    controller.dispose();
  });
}
