import 'package:flutter/material.dart';

import '../core/theme.dart';

class StartupErrorPage extends StatelessWidget {
  const StartupErrorPage({super.key, required this.error});

  final String error;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 68, color: AppColors.amber),
                  const SizedBox(height: 18),
                  const Text(
                    'VK Desk no pudo iniciar',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Este es el detalle técnico para identificar el problema:',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  SelectableText(error, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      );
}
