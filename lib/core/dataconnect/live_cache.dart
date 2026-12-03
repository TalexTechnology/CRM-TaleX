import 'dart:async';

/// Último valor conocido de una consulta remota + aviso a quien escucha.
///
/// `watch()` entrega el valor actual al suscribirse (o lo pide al servidor
/// la primera vez) y luego cada cambio. Los repositorios llaman [set] tras
/// escribir, así la UI se actualiza sin volver a consultar.
class LiveCache<T> {
  LiveCache(this._fetch);

  final Future<T> Function() _fetch;
  final _changes = StreamController<T>.broadcast();
  T? _value;
  bool _loaded = false;
  Future<T>? _inFlight;

  T? get valueOrNull => _value;

  Future<T> get() async => _loaded ? _value as T : refresh();

  /// Vuelve a leer del servidor. Llamadas simultáneas comparten la misma petición.
  Future<T> refresh() => _inFlight ??= () async {
        try {
          final v = await _fetch();
          set(v);
          return v;
        } finally {
          _inFlight = null;
        }
      }();

  void set(T value) {
    _value = value;
    _loaded = true;
    _changes.add(value);
  }

  Stream<T> watch() {
    StreamSubscription<T>? sub;
    late final StreamController<T> out;
    out = StreamController<T>(
      onListen: () {
        sub = _changes.stream.listen(out.add, onError: out.addError);
        if (_loaded) {
          out.add(_value as T);
        } else {
          refresh().catchError((Object e, StackTrace s) {
            out.addError(e, s);
            return Future<T>.error(e, s);
          }).ignore();
        }
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  void dispose() => _changes.close();
}

/// Ejecuta tareas una tras otra (evita carreras al escribir la misma fila).
class SerialQueue {
  Future<void> _tail = Future.value();

  Future<R> run<R>(Future<R> Function() task) {
    final result = _tail.then((_) => task());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }
}
