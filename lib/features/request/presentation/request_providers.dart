import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_request_repository.dart';
import '../data/photo_picker.dart';
import '../domain/request_repository.dart';

/// Aquí se cambia la publicación simulada por la real.
final requestRepositoryProvider = Provider<RequestRepository>(
  (ref) => const FakeRequestRepository(),
);

final photoPickerProvider = Provider<PhotoPicker>((ref) => const PhotoPicker());
