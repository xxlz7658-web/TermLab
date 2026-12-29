import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:termlab/app/router.dart';
import 'package:termlab/app/theme/app_theme.dart';

class TermLabApp extends StatefulWidget {
  const TermLabApp({super.key});

  @override
  State<TermLabApp> createState() => _TermLabAppState();
}

class _TermLabAppState extends State<TermLabApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildAppRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TermLab',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(),
      routerConfig: _router,
    );
  }
}
