/// Pregunta de opción única de la nueva solicitud.
class ServiceQuestion {
  const ServiceQuestion(this.title, this.options, {this.hint});

  final String title;
  final String? hint;
  final List<String> options;
}

const _whatHappens = 'Marca la opción que más se parece.';

/// Categorías con sus dos preguntas. Las opciones son las del simulador.
enum ServiceCategory {
  gasfiteria(
    'Gasfitería',
    ServiceQuestion('¿Qué pasa?', hint: _whatHappens, [
      'Fuga de agua',
      'Caño atascado',
      'Terma',
      'Instalación',
      'Otro',
    ]),
    ServiceQuestion(
      '¿Dónde es?',
      hint: 'La parte de la casa donde está el problema.',
      ['Cocina', 'Baño', 'Lavandería', 'Otro'],
    ),
  ),
  electricidad(
    'Electricidad',
    ServiceQuestion('¿Qué pasa?', hint: _whatHappens, [
      'Sin luz',
      'Tomacorriente',
      'Tablero',
      'Instalación',
      'Otro',
    ]),
    ServiceQuestion(
      '¿Dónde es?',
      hint: 'La parte de la casa donde está el problema.',
      ['Sala', 'Dormitorio', 'Cocina', 'Áreas comunes'],
    ),
  ),
  cerrajeria(
    'Cerrajería',
    ServiceQuestion('¿Qué necesitas?', [
      'Apertura',
      'Cambio de chapa',
      'Duplicado',
      'Puerta de garaje',
    ]),
    ServiceQuestion('¿Es urgente?', ['Estoy afuera', 'Puedo esperar']),
  ),
  limpieza(
    'Limpieza',
    ServiceQuestion('¿Qué tipo de limpieza?', [
      'Regular',
      'Profunda',
      'Post obra',
      'Mudanza',
    ]),
    ServiceQuestion('¿De qué tamaño es?', [
      'Hasta 50 m²',
      '50–80 m²',
      '80–120 m²',
      'Más de 120 m²',
    ]),
    needsLabel: true,
  ),
  pintura(
    'Pintura',
    ServiceQuestion('¿Qué hay que pintar?', [
      'Una habitación',
      'Departamento',
      'Fachada',
      'Retoque',
    ]),
    ServiceQuestion('¿Quién pone la pintura?', [
      'La pongo yo',
      'La trae el técnico',
    ]),
    needsLabel: true,
  ),
  aire(
    'Aire acond.',
    ServiceQuestion('¿Qué equipo es?', ['Split', 'Ventana', 'Central']),
    ServiceQuestion('¿Qué necesitas?', [
      'Mantenimiento',
      'No enfría',
      'Instalación',
    ]),
    needsLabel: true,
  );

  const ServiceCategory(
    this.label,
    this.first,
    this.second, {
    this.needsLabel = false,
  });

  final String label;
  final ServiceQuestion first;
  final ServiceQuestion second;

  /// "Regular · 50–80 m²" no se entiende solo: el título lleva la categoría.
  final bool needsLabel;
}
