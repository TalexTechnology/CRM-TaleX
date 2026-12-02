import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'src/bloc_union_generator.dart';

/// Builder registrado en build.yaml. Comparte el `.g.dart` del bloc
/// con otros generadores (json_serializable, etc.).
Builder blocUnionBuilder(BuilderOptions options) =>
    SharedPartBuilder([BlocUnionGenerator()], 'bloc_union');
