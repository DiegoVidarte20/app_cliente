import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/icon_note.dart';
import '../../domain/order.dart';

/// Avisa del adelanto antes de elegir.
class AdvanceNote extends StatelessWidget {
  const AdvanceNote(this.offer, {super.key});

  final Offer offer;

  @override
  Widget build(BuildContext context) => IconNote(
    'Pide un adelanto de ${formatMoney(offer.advance)} (30 %) al elegir',
    icon: AppIcons.wallet,
    iconSize: 14,
  );
}
