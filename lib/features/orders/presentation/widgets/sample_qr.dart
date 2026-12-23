import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

/// QR de muestra, igual que en el Figma: se ve real pero NO se puede escanear.
/// Reemplazar por el que entregue la pasarela de pago.
class SampleQr extends StatelessWidget {
  const SampleQr({super.key, this.size = 140});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Código QR de muestra',
      excludeSemantics: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: const _QrPainter(),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Container(
              width: size * 6 / 29,
              height: size * 6 / 29,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.brand,
                borderRadius: BorderRadius.circular(size * 1.5 / 29),
              ),
              child: Text(
                'C',
                textScaler: TextScaler.noScaling,
                style: AppText.title(size * 4 / 29, color: AppColors.onBrand),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter();

  static const _n = 29;

  static bool _reserved(int x, int y) =>
      (x < 8 && y < 8) ||
      (x > _n - 9 && y < 8) ||
      (x < 8 && y > _n - 9) ||
      (x >= 11 && x <= 17 && y >= 11 && y <= 17);

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.width / _n;
    final paint = Paint()..color = AppColors.text;
    RRect box(double x, double y, double s, double r) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * m, y * m, s * m, s * m),
          Radius.circular(r * m),
        );

    // Semilla fija: siempre sale el mismo dibujo.
    final random = math.Random(93431);
    for (var y = 0; y < _n; y++) {
      for (var x = 0; x < _n; x++) {
        final on = x == 6 || y == 6 ? (x + y).isEven : random.nextBool();
        if (on && !_reserved(x, y)) {
          canvas.drawRRect(box(x.toDouble(), y.toDouble(), 1, 0.25), paint);
        }
      }
    }

    final ring = Paint()
      ..color = AppColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = m;
    for (final (x, y) in const [(0.0, 0.0), (22.0, 0.0), (0.0, 22.0)]) {
      canvas
        ..drawRRect(box(x + 0.5, y + 0.5, 6, 1.6), ring)
        ..drawRRect(box(x + 2, y + 2, 3, 0.8), paint);
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => false;
}
