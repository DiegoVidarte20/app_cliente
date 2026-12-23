import '../domain/request_draft.dart';
import '../domain/request_repository.dart';

/// SIMULADO: no guarda ni envía nada. Reemplazar por la API real.
class FakeRequestRepository implements RequestRepository {
  const FakeRequestRepository();

  @override
  Future<void> publish(RequestDraft draft) =>
      Future.delayed(const Duration(milliseconds: 600));
}
