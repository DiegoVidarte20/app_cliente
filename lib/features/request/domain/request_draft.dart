import 'dart:typed_data';

import '../../profile/domain/address.dart';
import 'service_category.dart';

class RequestPhoto {
  const RequestPhoto({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Bloques del día, los del simulador.
enum TimeBlock {
  morning('Mañana', '8 a. m. – 12 m.'),
  afternoon('Tarde', '2 p. m. – 6 p. m.');

  const TimeBlock(this.label, this.hours);

  final String label;
  final String hours;
}

class VisitSlot {
  const VisitSlot(this.day, this.block);

  static const _weekdays = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];

  /// El primer bloque que se puede programar.
  factory VisitSlot.next() {
    final now = DateTime.now();
    return VisitSlot(
      DateTime(now.year, now.month, now.day + 1),
      TimeBlock.morning,
    );
  }

  final DateTime day;
  final TimeBlock block;

  static String dayLabel(DateTime day) =>
      '${_weekdays[day.weekday - 1]} ${day.day}';

  /// "jue 24 · mañana"
  String get label => '${dayLabel(day)} · ${block.label.toLowerCase()}';

  /// "jue 24 · mañana (8 a. m. – 12 m.)"
  String get fullLabel => '$label (${block.hours})';
}

/// Lo que el cliente va eligiendo en los 5 pasos.
class RequestDraft {
  const RequestDraft({
    this.category,
    this.firstAnswer,
    this.detail = '',
    this.secondAnswer,
    this.photos = const [],
    this.scheduled = false,
    this.slot,
    this.address,
  });

  static const maxPhotos = 3;

  final ServiceCategory? category;

  /// Respuestas a las dos preguntas de la categoría.
  final String? firstAnswer;
  final String detail;
  final String? secondAnswer;
  final List<RequestPhoto> photos;

  /// Falso: lo antes posible. Verdadero: en [slot].
  final bool scheduled;
  final VisitSlot? slot;
  final Address? address;

  /// "Fuga de agua · Baño"
  String get title => [
    if (category!.needsLabel) category!.label,
    firstAnswer,
    secondAnswer,
  ].join(' · ');

  bool get isReady =>
      category != null &&
      firstAnswer != null &&
      secondAnswer != null &&
      (!scheduled || slot != null);

  /// Las opciones dependen de la categoría: al cambiarla se borran las
  /// respuestas.
  RequestDraft withCategory(ServiceCategory value) => value == category
      ? this
      : RequestDraft(
          category: value,
          detail: detail,
          photos: photos,
          scheduled: scheduled,
          slot: slot,
          address: address,
        );

  RequestDraft copyWith({
    String? firstAnswer,
    String? detail,
    String? secondAnswer,
    List<RequestPhoto>? photos,
    bool? scheduled,
    VisitSlot? slot,
    Address? address,
  }) => RequestDraft(
    category: category,
    firstAnswer: firstAnswer ?? this.firstAnswer,
    detail: detail ?? this.detail,
    secondAnswer: secondAnswer ?? this.secondAnswer,
    photos: photos ?? this.photos,
    scheduled: scheduled ?? this.scheduled,
    slot: slot ?? this.slot,
    address: address ?? this.address,
  );
}
