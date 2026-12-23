/// Antes de elegir técnico no se comparten teléfonos: los datos de contacto se
/// liberan al aceptar una oferta. Es la misma regla del simulador.
///
/// Solo ayuda al cliente a no equivocarse; la API debe volver a revisarlo.
bool sharesContact(String text) => _phone.hasMatch(text) || _app.hasMatch(text);

const contactWarning =
    'Sin teléfonos ni WhatsApp: tus datos se comparten al elegir técnico.';

/// 7 dígitos o más, aunque vengan separados.
final _phone = RegExp(r'\d(?:[\s.-]?\d){6,}');
final _app = RegExp(r'was+ap|wh?ats+ap+|\bwsp\b|\bwpp\b', caseSensitive: false);
