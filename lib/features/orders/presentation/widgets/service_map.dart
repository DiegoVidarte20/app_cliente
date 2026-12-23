import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_icon.dart';

/// Mapa dibujado, como en el Figma. Reemplazar por uno real cuando la API
/// entregue la posición del técnico.
class ServiceMap extends StatelessWidget {
  const ServiceMap({super.key, required this.initials});

  final String initials;

  // Proporciones del dibujo de 390×280.
  static const _from = Alignment(-0.44, 0.58);
  static const _to = Alignment(0.425, -0.415);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Mapa con la ruta del técnico a tu casa',
      excludeSemantics: true,
      child: CustomPaint(
        painter: const _MapPainter(_from, _to),
        child: Stack(
          children: [
            _pin(
              _from,
              Text(
                initials,
                textScaler: TextScaler.noScaling,
                style: AppText.title(10, color: AppColors.onBrand),
              ),
            ),
            _pin(
              _to,
              const AppIcon(AppIcons.home, size: 15, color: AppColors.onBrand),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pin(Alignment at, Widget child) => Positioned.fill(
    child: LayoutBuilder(
      builder: (context, box) {
        final center = at.alongSize(box.biggest);
        return Stack(
          children: [
            Positioned(
              left: center.dx - 17,
              top: center.dy - 17,
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.card, width: 3),
                ),
                child: child,
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter(this.from, this.to);

  final Alignment from;
  final Alignment to;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.map);

    final street = Paint()
      ..color = AppColors.card.withValues(alpha: 0.6)
      ..strokeWidth = 2;
    for (var x = 43.0; x < size.width; x += 42) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), street);
    }
    for (var y = 43.0; y < size.height; y += 42) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), street);
    }

    final a = from.alongSize(size);
    final b = to.alongSize(size);
    final d = b - a;
    final route = Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(
        a.dx + d.dx * 0.35,
        a.dy + d.dy * 0.2,
        a.dx + d.dx * 0.53,
        a.dy + d.dy * 0.72,
        b.dx,
        b.dy,
      );
    final dash = Paint()
      ..color = AppColors.brand
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    for (final metric in route.computeMetrics()) {
      for (var p = 0.0; p < metric.length; p += 14) {
        canvas.drawPath(metric.extractPath(p, p + 6), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.from != from || old.to != to;
}
