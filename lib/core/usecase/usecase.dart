import '../error/result.dart';

/// Caso de uso asíncrono con parámetros.
abstract interface class UseCase<T, P> {
  Future<Result<T>> call(P params);
}

/// Caso de uso que expone un flujo reactivo.
abstract interface class StreamUseCase<T, P> {
  Stream<T> call(P params);
}

class NoParams {
  const NoParams();
}
