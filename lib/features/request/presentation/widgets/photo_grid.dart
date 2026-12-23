import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/request_draft.dart';
import 'photo_preview.dart';

/// Tres espacios: las fotos, el botón "Añadir" y los que quedan libres.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({
    super.key,
    required this.photos,
    required this.onAdd,
    required this.onRemove,
    this.height = 100,
  });

  final List<RequestPhoto> photos;
  final VoidCallback onAdd;
  final ValueChanged<RequestPhoto> onRemove;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (var i = 0; i < RequestDraft.maxPhotos; i++)
            Expanded(
              child: i < photos.length
                  ? _photo(context, photos[i], i + 1)
                  : i == photos.length
                  ? AddPhotoButton(onTap: onAdd)
                  : const CustomPaint(painter: _DashedBorder(AppColors.border)),
            ),
        ],
      ),
    );
  }

  Widget _photo(BuildContext context, RequestPhoto photo, int number) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: AppColors.map,
            child: Image.memory(
              photo.bytes,
              fit: BoxFit.cover,
              cacheWidth: 400,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
          Semantics(
            button: true,
            label: 'Ver foto $number',
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: () => showPhotoPreview(context, photo)),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: 'Quitar foto $number',
              onPressed: () => onRemove(photo),
              icon: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                ),
                child: const AppIcon(
                  AppIcons.cerrar,
                  size: 14,
                  color: AppColors.onBrand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Recuadro punteado para añadir una foto.
class AddPhotoButton extends StatelessWidget {
  const AddPhotoButton({super.key, required this.onTap, this.label = 'Añadir'});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Añadir foto',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            painter: const _DashedBorder(AppColors.textSecondary),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                const AppIcon(AppIcons.cam, size: 18),
                Text(label, style: AppText.body(12, weight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(11.25),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
