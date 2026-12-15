import 'package:flutter/material.dart';

import '../core/theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.subtitle, this.large = false});

  final String title;
  final String? subtitle;

  /// Encabezado grande, para el título de una pantalla.
  final bool large;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(2, large ? 20 : 22, 2, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: large ? 25 : 18,
                fontWeight: large ? FontWeight.w900 : FontWeight.w800,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(subtitle!, style: const TextStyle(color: AppColors.muted)),
            ],
          ],
        ),
      );
}
