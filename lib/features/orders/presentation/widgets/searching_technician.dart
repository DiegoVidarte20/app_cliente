import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/icon_note.dart';
import '../../../../core/widgets/notice_box.dart';
import '../../domain/order.dart';

/// Reserva a precio fijo que todavía no toma ningún técnico. No está en el
/// Figma: cuando alguien la toma, se convierte en "Servicio en curso".
class SearchingTechnician extends StatelessWidget {
  const SearchingTechnician({
    super.key,
    required this.order,
    required this.onCancel,
  });

  final Order order;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: 'Tu reserva', onBack: context.pop),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 24, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    const Center(
                      child: SizedBox.square(
                        dimension: 44,
                        child: CircularProgressIndicator(
                          color: AppColors.brand,
                          strokeWidth: 4,
                        ),
                      ),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'Buscando técnico',
                        textAlign: TextAlign.center,
                        style: AppText.title(20, height: 1.2),
                      ),
                    ),
                    Text(
                      'La toma el primer técnico verificado disponible.',
                      textAlign: TextAlign.center,
                      style: AppText.note,
                    ),
                    AppCard(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [
                            Expanded(
                              child: Text(
                                order.title,
                                style: AppText.body(
                                  14,
                                  weight: FontWeight.w700,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            if (order.fixedPrice case final fixed?)
                              Text(
                                formatSoles(fixed.price),
                                style: AppText.title(20),
                              ),
                          ],
                        ),
                        IconNote(
                          order.slot?.fullLabel ?? order.whenLabel,
                          icon: AppIcons.clock,
                          iconSize: 15,
                        ),
                        IconNote(
                          order.address.name,
                          icon: AppIcons.pin,
                          iconSize: 15,
                        ),
                      ],
                    ),
                    const NoticeBox(
                      'Precio fijo con Garantía CHAMBA y boletas. Pagas al '
                      'terminar, cuando confirmes el trabajo.',
                    ),
                    AppButton(
                      label: 'Cancelar reserva',
                      style: AppButtonStyle.ghost,
                      small: true,
                      onPressed: onCancel,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
