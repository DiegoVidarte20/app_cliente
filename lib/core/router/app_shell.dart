import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/orders/presentation/orders_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/app_count_badge.dart';
import '../widgets/app_icon.dart';

/// Pestañas con la barra inferior de App Cliente.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _homeTab = 0;
  static const _requestsTab = 1;
  static const _tabs = [
    (AppIcons.home, 'Inicio'),
    (AppIcons.list, 'Solicitudes'),
    (AppIcons.clock, 'Historial'),
    (AppIcons.user, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeOrdersProvider).length;

    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  for (final (i, (icon, label)) in _tabs.indexed)
                    Expanded(
                      child: _Tab(
                        icon: icon,
                        label: label,
                        active: i == shell.currentIndex,
                        badge: i == _requestsTab ? active : 0,
                        // Tocar la pestaña activa vuelve a su inicio. Inicio
                        // siempre abre limpio, no en un aviso ya atendido.
                        onTap: () => shell.goBranch(
                          i,
                          initialLocation:
                              i == _homeTab || i == shell.currentIndex,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.active,
    required this.badge,
    required this.onTap,
  });

  final AppIcons icon;
  final String label;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.text : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 70),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // La pastilla lima marca en qué pestaña estás.
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    width: 56,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.lime
                          : AppColors.lime.withValues(alpha: 0),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AppIcon(icon, size: 22, color: color),
                  ),
                  if (badge > 0)
                    Positioned(
                      left: 33,
                      top: -3,
                      child: Semantics(
                        label: '$badge en curso',
                        excludeSemantics: true,
                        child: AppCountBadge(badge),
                      ),
                    ),
                ],
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  11,
                  weight: active ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
