import 'dart:convert';

import '../../profile/data/mock_profile.dart';
import '../../request/domain/request_draft.dart';
import '../../request/domain/service_category.dart';
import '../domain/order.dart';
import '../domain/wallet.dart';
import 'mock_technicians.dart';

/// Datos de ejemplo del Figma. Reemplazar por la API real.

/// S/ 12.50 ganados hace 19 días.
Wallet mockWallet() => const Wallet(
  [],
).earn(1250, DateTime.now().subtract(const Duration(days: 19)));

const mockArrivalCode = '48 21';
const mockPaymentPhone = '987 000 111';

List<Order> mockOrders() {
  final created = DateTime.now().subtract(const Duration(minutes: 4));

  return [
    Order(
      id: 'fuga',
      category: ServiceCategory.gasfiteria,
      title: 'Fuga de agua · Baño',
      createdAt: created,
      address: mockProfile.mainAddress,
      detail: 'Gotea por la llave de paso, el piso se moja cada noche.',
      // Un solo píxel gris: hace de foto mientras no haya una real.
      photos: [
        RequestPhoto(
          name: 'foto_baño.png',
          bytes: base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGO48/gNAAVKAqxP9a7MAAAAAElFTkSuQmCC',
          ),
        ),
      ],
      views: 6,
      offers: const [
        Offer(
          technician: mockMarco,
          price: 10593,
          arrivalMinutes: 25,
          worksLink: 'Ver 3 trabajos',
          quote: '"Por la foto lo resuelvo en la visita; llevo repuesto."',
          note: 'puntualidad 93 %',
          recommended: true,
        ),
        Offer(
          technician: mockDaniel,
          price: 12607,
          arrivalMinutes: 50,
          worksLink: 'Ver 1 trabajo',
        ),
        Offer(
          technician: mockJorge,
          price: 12947,
          arrivalMinutes: 30,
          worksLink: 'Ver 6 trabajos · 2 en tu edificio',
        ),
      ],
      questions: {
        'marco': [
          ChatMessage(
            '¿La fuga es constante o solo al abrir la llave? '
            '¿De qué material es la tubería?',
            created.add(const Duration(minutes: 2)),
          ),
        ],
        'jorge': const [],
      },
    ),
    Order(
      id: 'limpieza-oct',
      category: ServiceCategory.limpieza,
      title: 'Limpieza de departamento',
      createdAt: DateTime(2026, 10, 31),
      address: mockProfile.mainAddress,
      stage: OrderStage.closed,
      chosen: const Offer(
        technician: mockRosa,
        price: 9181,
        arrivalMinutes: 0,
        worksLink: '',
      ),
      paid: 9181,
      paymentLabel: 'Plin',
      stars: 5,
      closedAt: DateTime(2026, 10, 31),
    ),
    Order(
      id: 'chapa-oct',
      category: ServiceCategory.cerrajeria,
      title: 'Cambio de chapa',
      createdAt: DateTime(2026, 10, 17),
      address: mockProfile.mainAddress,
      stage: OrderStage.closed,
      chosen: const Offer(
        technician: mockLuis,
        price: 14124,
        arrivalMinutes: 0,
        worksLink: '',
      ),
      paid: 14124,
      paymentLabel: 'Tarjeta',
      stars: 4,
      closedAt: DateTime(2026, 10, 17),
    ),
  ];
}
