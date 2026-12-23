import 'package:image_picker/image_picker.dart';

import '../domain/request_draft.dart';

/// Envuelve image_picker para poder reemplazarlo en los tests.
class PhotoPicker {
  const PhotoPicker();

  bool get hasCamera => ImagePicker().supportsImageSource(ImageSource.camera);

  /// Devuelve null si el usuario cancela.
  Future<RequestPhoto?> pick({required bool fromCamera}) async {
    final file = await ImagePicker().pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      // Reducida: pesa menos al subir y basta para cotizar.
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (file == null) return null;
    return RequestPhoto(name: file.name, bytes: await file.readAsBytes());
  }
}
