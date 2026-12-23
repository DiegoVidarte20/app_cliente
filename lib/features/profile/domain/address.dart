class Address {
  const Address({required this.id, required this.name, required this.street});

  final String id;

  /// "Edificio Los Pinos · Dpto 502"
  final String name;

  /// "Av. Pardo 1234, Miraflores"
  final String street;

  /// Más corto, para el saludo de Inicio.
  String get shortName => name.replaceFirst('Edificio ', '');
}
