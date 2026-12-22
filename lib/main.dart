import 'package:material_ui/material_ui.dart';
import 'screens/home_shell.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TempoFlowApp());
}

class TempoFlowApp extends StatefulWidget {
  final AppController? controller;

  const TempoFlowApp({super.key, this.controller});

  @override
  State<TempoFlowApp> createState() => _TempoFlowAppState();
}

class _TempoFlowAppState extends State<TempoFlowApp> {
  late final AppController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppController();
    if (!_controller.isLoaded) {
      _controller.init();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'TempoFlow',
          debugShowCheckedModeBanner: false,
          themeMode: _controller.settings.themeMode,
          theme: AppTheme.buildLight(),
          darkTheme: AppTheme.buildDark(),
          home: _controller.isLoaded
              ? HomeShell(controller: _controller)
              : const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
        );
      },
    );
  }
}
