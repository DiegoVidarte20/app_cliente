import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum Assistant {
  rosita('Rosita', 'R', AppColors.rosita),
  juan('Juan', 'J', AppColors.juan),
  carlos('Don Carlos', 'DC', AppColors.carlos),
  martin('Martín', 'M', AppColors.martin);

  const Assistant(this.label, this.initials, this.color);

  final String label;
  final String initials;
  final Color color;
}

class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar(this.assistant, {super.key, this.size = 48});

  final Assistant assistant;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: assistant.color,
          shape: BoxShape.circle,
        ),
        child: Text(
          assistant.initials,
          textScaler: TextScaler.noScaling,
          style: AppText.title(size * 17 / 48),
        ),
      ),
    );
  }
}
