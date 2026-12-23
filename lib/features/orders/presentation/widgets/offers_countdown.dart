import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_tag.dart';

/// Tiempo que queda para recibir ofertas. Avisa una vez al llegar a cero.
class OffersCountdown extends StatefulWidget {
  const OffersCountdown({
    super.key,
    required this.closesAt,
    required this.onClosed,
  });

  final DateTime closesAt;
  final VoidCallback onClosed;

  @override
  State<OffersCountdown> createState() => _OffersCountdownState();
}

class _OffersCountdownState extends State<OffersCountdown> {
  Timer? _timer;

  // Se mide contra la hora de cierre: así no se atrasa con la app en segundo
  // plano.
  Duration get _left => widget.closesAt.difference(DateTime.now());

  @override
  void initState() {
    super.initState();
    if (_left > Duration.zero) {
      _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick(Timer timer) {
    setState(() {});
    if (_left > Duration.zero) return;
    timer.cancel();
    widget.onClosed();
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    return left > Duration.zero
        ? AppTag(
            'ABIERTAS · ${formatCountdown(left)}',
            tone: AppTagTone.warning,
          )
        : const AppTag('CERRADA', tone: AppTagTone.neutral);
  }
}
