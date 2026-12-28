import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_button.dart';

/// Hoja inferior con el estilo de la app. Sube con el teclado.
///
/// Con [draggable] en falso no se cierra al arrastrarla: ese gesto no respeta
/// PopScope.
Future<T?> showAppSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool draggable = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  backgroundColor: AppColors.card,
  enableDrag: draggable,
  showDragHandle: draggable,
  builder: (context) => Padding(
    padding: EdgeInsets.only(
      bottom: MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, draggable ? 0 : 22, 18, 16),
        child: builder(context),
      ),
    ),
  ),
);

/// Pide confirmar algo que no se puede deshacer. Cerrar la hoja es un "no".
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
}) async =>
    await showAppSheet<bool>(
      context,
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(title, style: AppText.title(19)),
          Text(message, style: AppText.note),
          const SizedBox(height: 4),
          AppButton(
            label: confirm,
            onPressed: () => Navigator.pop(context, true),
          ),
          AppButton(
            label: 'Volver',
            style: AppButtonStyle.ghost,
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    ) ??
    false;
