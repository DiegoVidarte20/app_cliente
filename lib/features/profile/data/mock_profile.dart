import '../domain/address.dart';
import '../domain/saved_card.dart';
import '../domain/user_profile.dart';

/// Datos de ejemplo del Figma. Reemplazar por la API real.
const mockProfile = UserProfile(
  fullName: 'Christian Rojas',
  dni: '45871234',
  phone: '987654321',
  nickname: 'Christian',
  addresses: [
    Address(
      id: 'pinos',
      name: 'Edificio Los Pinos · Dpto 502',
      street: 'Av. Pardo 1234, Miraflores',
    ),
  ],
  mainAddressId: 'pinos',
  cards: [
    SavedCard(
      id: 'visa-4417',
      brand: 'Visa',
      last4: '4417',
      expiry: '08/28',
      kind: 'Débito',
    ),
  ],
  defaultPayment: 'yape',
);
