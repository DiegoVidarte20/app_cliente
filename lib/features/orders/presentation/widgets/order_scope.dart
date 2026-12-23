import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_header.dart';
import '../../domain/order.dart';
import '../orders_providers.dart';

/// Busca la solicitud de la ruta y avisa si ya no existe.
class OrderScope extends ConsumerWidget {
  const OrderScope({super.key, required this.id, required this.builder});

  final String id;
  final Widget Function(Order order) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider(id));
    if (order != null) return builder(order);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Mis solicitudes',
              onBack: () => context.go(AppRoutes.requests),
            ),
            Text('Esta solicitud ya no existe', style: AppText.note),
          ],
        ),
      ),
    );
  }
}
