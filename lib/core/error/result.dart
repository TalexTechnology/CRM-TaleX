import 'failure.dart';

/// Resultado de un caso de uso: [Ok] con valor o [Err] con [Failure].
sealed class Result<T> {
  const Result();

  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) =>
      switch (this) {
        Ok<T>(:final value) => onOk(value),
        Err<T>(:final failure) => onErr(failure),
      };
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Envuelve una llamada al repositorio y traduce excepciones a [Failure].
Future<Result<T>> guard<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on Failure catch (f) {
    return Err(f);
  } catch (e) {
    return Err(UnexpectedFailure(e.toString()));
  }
}
