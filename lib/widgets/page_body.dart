import 'package:flutter/material.dart';

/// Lista desplazable centrada con ancho máximo, para que las pantallas
/// se vean bien tanto en celular como en tablet o escritorio.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.bottomPadding = 24});

  final List<Widget> children;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
            children: children,
          ),
        ),
      );
}
