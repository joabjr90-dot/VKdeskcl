import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'features/auth/auth_gate.dart';
import 'features/startup_error_page.dart';

class VKDeskApp extends StatelessWidget {
  const VKDeskApp({super.key, this.startupError});

  /// Si Firebase no pudo iniciar, se muestra una pantalla de diagnóstico.
  final Object? startupError;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VK Desk',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: startupError == null
            ? const AuthGate()
            : StartupErrorPage(error: startupError.toString()),
      );
}
