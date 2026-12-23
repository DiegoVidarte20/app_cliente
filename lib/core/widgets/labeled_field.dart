import 'package:flutter/material.dart';

import '../theme/app_text.dart';

/// Etiqueta encima de un campo, con una nota opcional debajo.
class LabeledField extends StatelessWidget {
  const LabeledField(this.label, {super.key, required this.child, this.note});

  final String label;
  final Widget child;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        // El campo ya trae su propia etiqueta para lectores de pantalla.
        ExcludeSemantics(
          child: Text(label, style: AppText.body(13, weight: FontWeight.w700)),
        ),
        child,
        if (note != null) Text(note!, style: AppText.note),
      ],
    );
  }
}
