import 'package:flutter/material.dart';

import '../theme/app_text.dart';
import 'app_icon.dart';
import 'app_icon_button.dart';

/// Encabezado de pantalla. [trailing] va a la derecha, en la misma fila.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: Row(
          spacing: 10,
          children: [
            if (onBack != null)
              AppIconButton(
                icon: AppIcons.back,
                tooltip: 'Volver',
                onPressed: onBack!,
              ),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: AppText.title(19)),
                  ),
                  if (subtitle != null) Text(subtitle!, style: AppText.caption),
                ],
              ),
            ),
            if (trailing != null)
              Expanded(
                flex: 3,
                // Si no entra se achica, para no aplastar el título.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: trailing,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
