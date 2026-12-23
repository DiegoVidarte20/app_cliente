import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/app_toggles.dart';
import '../../../core/widgets/icon_note.dart';
import '../../../core/widgets/notice_box.dart';
import '../../orders/presentation/orders_providers.dart';
import 'profile_providers.dart';

/// Figma: 21c · Métodos de pago
class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final notifier = ref.read(profileProvider.notifier);

    Widget method(String id, Widget leading, String title, String detail) {
      final selected = profile.defaultPayment == id;
      return AppListRow(
        leading: leading,
        title: title,
        detail: detail,
        tag: selected ? const AppTag('PREDETERMINADO') : null,
        selected: selected,
        trailing: AppRadioDot(selected: selected),
        onTap: () => notifier.setDefaultPayment(id),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: 'Métodos de pago', onBack: context.pop),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    const NoticeBox(
                      'Pagas solo cuando el trabajo termina y lo confirmas.',
                    ),
                    Text('ELIGE CÓMO PAGAR', style: AppText.overline()),
                    AppListCard(
                      children: [
                        method(
                          'yape',
                          const AppIconBox(
                            AppIcons.celular,
                            background: AppColors.yapeSoft,
                            color: AppColors.yape,
                          ),
                          'Yape',
                          '${profile.maskedPhone} · o escaneando el QR',
                        ),
                        method(
                          'plin',
                          const AppIconBox(
                            AppIcons.qr,
                            background: AppColors.plinSoft,
                            color: AppColors.plin,
                          ),
                          'Plin',
                          'Escaneas el QR desde la app de tu banco. No hay que '
                              'vincular nada.',
                        ),
                        for (final card in profile.cards)
                          method(
                            card.id,
                            const AppIconBox(AppIcons.tarjeta),
                            card.label,
                            card.detail,
                          ),
                        AppListRow(
                          leading: const AppIconBox(
                            AppIcons.mas,
                            background: AppColors.lime,
                          ),
                          title: 'Agregar tarjeta',
                          trailing: const AppIcon(AppIcons.flecha, size: 16),
                          onTap: () => context.push(AppRoutes.addCard),
                        ),
                      ],
                    ),
                    Text('BILLETERA CHAMBA', style: AppText.overline()),
                    AppListCard(
                      children: [
                        AppListRow(
                          leading: const AppIconBox(
                            AppIcons.wallet,
                            background: AppColors.lime,
                          ),
                          title:
                              '${formatMoney(ref.watch(walletBalanceProvider))} '
                              'disponibles',
                          detail: 'Se descuenta de la tarifa CHAMBA',
                          trailing: AppSwitch(
                            label: 'Usar la billetera al pagar',
                            value: profile.useWallet,
                            onChanged: notifier.setUseWallet,
                          ),
                        ),
                      ],
                    ),
                    const IconNote(
                      'Los datos de tu tarjeta los guarda la pasarela de pago, '
                      'no CHAMBA.',
                      icon: AppIcons.candado,
                      iconSize: 14,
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
