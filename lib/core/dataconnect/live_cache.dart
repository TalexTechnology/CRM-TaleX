import 'dart:async';

/// Último valor conocido de una consulta remota + aviso a quien escucha.
///
/// `watch()` entrega el valor actual al suscribirse (o lo pide al servidor
/// la primera vez) y luego cada cambio. Los repositorios llaman [set] tras
/// escribir, así la UI se actualiza sin volver a consultar.
///
/// Con [pollEvery], mientras alguien escuche, vuelve a consultar cada tanto
/// para traer lo que cambiaron otras personas del equipo.
class LiveCache<T> {
  LiveCache(this._fetch, {this.pollEvery});

  final Future<T> Function() _fetch;
  final Duration? pollEvery;
  Timer? _poll;
  int _listeners = 0;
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
        _listeners++;
        _startPolling();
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
      onCancel: () {
        _listeners--;
        if (_listeners <= 0) _stopPolling();
        return sub?.cancel();
      },
    );
    return out.stream;
  }

  void _startPolling() {
    final every = pollEvery;
    if (every == null || _poll != null) return;
    _poll = Timer.periodic(every, (_) {
      // Un fallo de red no rompe la vista: queda el último valor bueno.
      refresh().ignore();
    });
  }

  void _stopPolling() {
    _poll?.cancel();
    _poll = null;
  }

  void dispose() {
    _stopPolling();
    _changes.close();
  }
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
