import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// Íconos exportados de la página Base de Figma (24×24).
enum AppIcons {
  aire,
  back,
  bell,
  cam,
  candado,
  celular,
  cerrajeria,
  cerrar,
  chat,
  check,
  clock,
  copiar,
  documento,
  electricidad,
  enviar,
  factura,
  flecha,
  gasfiteria,
  home,
  lapiz,
  limpieza,
  list,
  mas,
  phone,
  pin,
  pintura,
  pregunta,
  qr,
  salir,
  shield,
  tarjeta,
  user,
  verificado,
  wallet,
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color = AppColors.text,
  });

  final AppIcons icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture(
      _IconLoader('assets/icons/${icon.name}.svg', strokeWidth: 48 / size),
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}

/// En Figma el trazo mide siempre 2, sea cual sea el tamaño del ícono. Al
/// escalar un SVG el trazo también se encoge, así que aquí se compensa.
class _IconLoader extends SvgLoader<String> {
  const _IconLoader(this.asset, {required this.strokeWidth});

  final String asset;
  final double strokeWidth;

  @override
  Future<String?> prepareMessage(BuildContext? context) =>
      rootBundle.loadString(asset);

  @override
  String provideSvg(String? message) =>
      message!.replaceAll('stroke-width="2"', 'stroke-width="$strokeWidth"');

  @override
  bool operator ==(Object other) =>
      other is _IconLoader &&
      other.asset == asset &&
      other.strokeWidth == strokeWidth;

  @override
  int get hashCode => Object.hash(asset, strokeWidth);
}
