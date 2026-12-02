/// Marca una clase `sealed` (estado o evento de un BLoC) para que
/// `talex_bloc_gen` genere en el `.g.dart` del bloc los métodos
/// `map`, `maybeMap` y `mapOrNull` sobre todas sus subclases.
class BlocUnion {
  const BlocUnion();
}

const blocUnion = BlocUnion();
