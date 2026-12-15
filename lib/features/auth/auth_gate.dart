import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/services.dart';
import '../../widgets/state_views.dart';
import '../home/home_shell.dart';
import 'login_page.dart';

/// Decide si se muestra el login o la app, según la sesión.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: Services.auth.authChanges,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: LoadingView(label: 'Preparando VK Desk…'),
            );
          }
          return snap.data == null ? const LoginPage() : const HomeShell();
        },
      );
}
