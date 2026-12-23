import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../domain/request_draft.dart';

/// Muestra la foto en una ventana flotante. Se amplía con dos dedos y se cierra
/// con la X, tocando fuera o con el botón atrás.
Future<void> showPhotoPreview(BuildContext context, RequestPhoto photo) =>
    showDialog<void>(
      context: context,
      barrierLabel: 'Cerrar foto',
      builder: (context) => _PhotoPreview(photo: photo),
    );

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.photo});

  final RequestPhoto photo;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // Para poder cerrarla aunque la foto aún no cargue.
          minHeight: 160,
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              maxScale: 4,
              child: Image.memory(
                photo.bytes,
                width: double.infinity,
                fit: BoxFit.contain,
                semanticLabel: 'Foto del problema',
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: AppIconButton(
                icon: AppIcons.cerrar,
                tooltip: 'Cerrar foto',
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
