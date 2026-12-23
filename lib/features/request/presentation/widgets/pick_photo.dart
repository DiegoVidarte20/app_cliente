import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_snack.dart';
import '../../domain/request_draft.dart';
import '../request_providers.dart';
import 'request_sheets.dart';

/// Pregunta cámara o galería y devuelve la foto, o null si no se eligió.
Future<RequestPhoto?> pickPhoto(BuildContext context, WidgetRef ref) async {
  final picker = ref.read(photoPickerProvider);
  final fromCamera = picker.hasCamera
      ? await showPhotoSourceSheet(context)
      : false;
  if (fromCamera == null) return null;
  try {
    return await picker.pick(fromCamera: fromCamera);
  } on PlatformException {
    if (context.mounted) {
      showAppSnack(
        context,
        'No se pudo abrir la ${fromCamera ? 'cámara' : 'galería'}. '
        'Revisa los permisos de la app.',
      );
    }
    return null;
  }
}
