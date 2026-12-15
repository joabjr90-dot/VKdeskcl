import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../models/app_user.dart';
import '../../services/services.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/page_body.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';

Future<void> confirmSignOut(BuildContext context) async {
  final ok = await confirmDialog(
    context,
    title: 'Cerrar sesión',
    message: '¿Quieres salir de tu cuenta en este dispositivo?',
    confirmLabel: 'Cerrar sesión',
  );
  if (ok) await Services.auth.signOut();
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Stream<AppUser> _profile = Services.auth.watchProfile();

  @override
  Widget build(BuildContext context) => StreamBuilder<AppUser>(
        stream: _profile,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(message: friendlyError(snap.error!));
          if (!snap.hasData) return const LoadingView();
          final user = snap.data!;

          return PageBody(
            children: [
              const SectionHeader(
                'Mi cuenta',
                subtitle: 'Información de tu sesión',
                large: true,
              ),
              const SizedBox(height: 8),
              Center(
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.violet.withValues(alpha: .2),
                  child: const Icon(Icons.person, size: 42, color: AppColors.violet),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  user.name,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
              ),
              Center(
                child: Text(user.email, style: const TextStyle(color: AppColors.muted)),
              ),
              const SizedBox(height: 18),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Rol'),
                  subtitle: Text(user.roleLabel),
                ),
              ),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.cloud_done_outlined, color: AppColors.mint),
                  title: Text('Base de datos'),
                  subtitle: Text('Firebase · Sincronización en línea'),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'VK Desk Beta. Antes de usar con clientes reales, configura '
                  'permisos por rol y revisa las reglas de seguridad de Firestore.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => confirmSignOut(context),
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ],
          );
        },
      );
}
