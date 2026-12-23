import 'package:flutter/material.dart';

import '../../../../core/widgets/app_tag.dart';
import '../../domain/technician.dart';

/// "PRO", "ÉLITE", "BASE", o "NUEVO" si tiene pocos trabajos.
class LevelTag extends StatelessWidget {
  const LevelTag(this.technician, {super.key});

  final Technician technician;

  @override
  Widget build(BuildContext context) {
    if (technician.isNew) {
      return const AppTag('NUEVO', tone: AppTagTone.success);
    }
    return AppTag(
      technician.level.label,
      tone: technician.level == TechnicianLevel.base
          ? AppTagTone.neutral
          : AppTagTone.lime,
    );
  }
}
