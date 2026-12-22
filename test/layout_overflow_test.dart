import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tempoflow/main.dart';
import 'package:tempoflow/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('No layout overflow across all tabs and editor on 360x780 phone',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = AppController();
    await controller.init();

    await tester.pumpWidget(TempoFlowApp(controller: controller));
    await tester.pumpAndSettle();

    // Open New Task sheet and verify no overflow
    await tester.tap(find.text('New Task'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Schedule tab
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();

    // Insights tab
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    // Settings tab + switch to Dark mode
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    // Back to Tasks tab in dark mode
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();

    controller.dispose();
  });
}
