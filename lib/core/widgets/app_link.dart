import 'package:flutter/material.dart';

import '../theme/app_text.dart';

/// Texto en negrita que se puede tocar.
class AppLink extends StatelessWidget {
  const AppLink(this.text, {super.key, required this.onTap, this.size = 13});

  final String text;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(text, style: AppText.body(size, weight: FontWeight.w700)),
        ),
      ),
    );
  }
}
