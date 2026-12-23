import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/app_toggles.dart';
import '../../../core/widgets/icon_note.dart';
import '../../orders/presentation/orders_providers.dart';
import '../domain/address.dart';
import '../domain/user_profile.dart';
import 'profile_providers.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/profile_sheets.dart';

/// Figma: 21 · Mi perfil
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _toggleInvoice(
    BuildContext context,
    WidgetRef ref,
    bool on,
  ) async {
    final ruc = on ? await showRucSheet(context) : null;
    if (on && ruc == null) return;
    ref.read(profileProvider.notifier).setRuc(ruc);
  }

  Future<void> _makeMain(
    BuildContext context,
    WidgetRef ref,
    Address address,
  ) async {
    final confirmed = await showConfirmSheet(
      context,
      title: '¿Usar como principal?',
      message: '${address.name} saldrá primero en tus solicitudes.',
      confirm: 'Sí, usar esta',
    );
    if (confirmed) {
      ref.read(profileProvider.notifier).setMainAddress(address.id);
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmSheet(
      context,
      title: '¿Cerrar sesión?',
      message: 'Para volver a entrar te enviaremos un código por WhatsApp.',
      confirm: 'Sí, cerrar sesión',
    );
    if (!confirmed || !context.mounted) return;
    context.go(AppRoutes.login);
    clearSession(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final late = ref.watch(lateCancellationsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Mi perfil'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _Identity(profile),
                    if (late > 0)
                      IconNote(
                        late == 1
                            ? '1 cancelación con el técnico en camino'
                            : '$late cancelaciones con el técnico en camino',
                      ),
                    Text('MIS DIRECCIONES', style: AppText.overline()),
                    AppListCard(
                      children: [
                        for (final address in profile.addresses)
                          _address(context, ref, profile, address),
                        AppListRow(
                          leading: const AppIcon(AppIcons.mas, size: 18),
                          title: 'Agregar dirección',
                          titleSize: 13,
                          onTap: () async {
                            final added = await showAddAddressSheet(context);
                            if (added != null && context.mounted) {
                              showAppSnack(context, 'Dirección guardada');
                            }
                          },
                        ),
                      ],
                    ),
                    Text('CUENTA', style: AppText.overline()),
                    _account(context, ref, profile),
                    _LogoutButton(onTap: () => _logout(context, ref)),
                    Text(
                      'CHAMBA v1.0',
                      textAlign: TextAlign.center,
                      style: AppText.note.copyWith(fontSize: 11),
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

  Widget _address(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
    Address address,
  ) {
    final main = address.id == profile.mainAddressId;

    return AppListRow(
      leading: const AppIcon(AppIcons.pin, size: 18),
      title: address.name,
      detail: address.street,
      titleSize: 13,
      trailing: main ? const AppTag('PRINCIPAL') : null,
      onTap: main ? null : () => _makeMain(context, ref, address),
    );
  }

  Widget _account(BuildContext context, WidgetRef ref, UserProfile profile) {
    const arrow = AppIcon(
      AppIcons.flecha,
      size: 16,
      color: AppColors.textSecondary,
    );

    return AppListCard(
      children: [
        AppListRow(
          leading: const AppIconBox(AppIcons.wallet, size: 36),
          title: 'Métodos de pago',
          trailing: Row(
            spacing: 12,
            children: [
              Text(profile.defaultPaymentLabel, style: AppText.caption),
              arrow,
            ],
          ),
          onTap: () => context.push(AppRoutes.paymentMethods),
        ),
        AppListRow(
          leading: const AppIconBox(AppIcons.factura, size: 36),
          title: 'Necesito factura (RUC)',
          detail: profile.ruc == null
              ? 'La boleta del técnico siempre va con tu DNI'
              : 'RUC ${profile.ruc}',
          trailing: AppSwitch(
            label: 'Necesito factura',
            value: profile.ruc != null,
            onChanged: (on) => _toggleInvoice(context, ref, on),
          ),
        ),
        AppListRow(
          leading: const AppIconBox(AppIcons.bell, size: 36),
          title: 'Notificaciones',
          trailing: arrow,
          onTap: () => context.go(AppRoutes.notifications),
        ),
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity(this.profile);

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        ProfileAvatar(profile, size: 56),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(
                profile.fullName,
                style: AppText.body(16, weight: FontWeight.w700),
              ),
              Text(
                'DNI ••••${profile.dniEnding} · ${profile.maskedPhone}',
                style: AppText.caption,
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(6, 3, 7, 3),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    const AppIcon(
                      AppIcons.verificado,
                      size: 12,
                      color: AppColors.success,
                    ),
                    Text(
                      'Verificado',
                      style: AppText.body(
                        11,
                        weight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AppLink('Editar', onTap: () => context.push(AppRoutes.editProfile)),
      ],
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.errorSoft,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                const AppIcon(AppIcons.salir, size: 18, color: AppColors.error),
                Text(
                  'Cerrar sesión',
                  style: AppText.body(
                    14,
                    weight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
