import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/login_screen.dart';
import 'screens/shell_screen.dart';
import 'state/session_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const DefectPredictApp());
}

class DefectPredictApp extends StatelessWidget {
  const DefectPredictApp({super.key, this.session});

  final SessionController? session;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => session ?? SessionController(),
      child: MaterialApp(
        title: 'DefectPredict',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();

    if (!session.ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return session.isSignedIn ? const ShellScreen() : const LoginScreen();
  }
}
