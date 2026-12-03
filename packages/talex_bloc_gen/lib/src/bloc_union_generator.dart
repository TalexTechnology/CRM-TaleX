import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

/// Genera `map`, `maybeMap` y `mapOrNull` para una clase `sealed`
/// anotada con `@blocUnion`. Las variantes son todas las subclases
/// concretas declaradas en la misma librería (el bloc + sus `part`).
class BlocUnionGenerator extends GeneratorForAnnotation<BlocUnion> {
  @override
  String generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) {
    if (element is! ClassElement || !element.isSealed) {
      throw InvalidGenerationSourceError(
        '@blocUnion solo aplica a clases sealed.',
        element: element,
      );
    }

    final base = element.name!;
    final variants = element.library.classes
        .where((c) => c != element && !c.isAbstract && !c.isSealed)
        .where((c) => c.allSupertypes.any((t) => t.element == element))
        .toList();

    if (variants.isEmpty) {
      throw InvalidGenerationSourceError(
        '$base no tiene subclases concretas en la librería.',
        element: element,
      );
    }

    final stem = _stem(base);
    final entries = [
      for (final v in variants) (type: v.name!, param: _paramName(v.name!, stem)),
    ];

    final b = StringBuffer()
      ..writeln('extension ${base}Map on $base {')
      // map
      ..writeln('  R map<R>({')
      ..writeAll(entries.map((e) => '    required R Function(${e.type} value) ${e.param},\n'))
      ..writeln('  }) {')
      ..writeln('    final self = this;')
      ..writeln('    return switch (self) {')
      ..writeAll(entries.map((e) => '      ${e.type}() => ${e.param}(self),\n'))
      ..writeln('    };')
      ..writeln('  }')
      ..writeln()
      // maybeMap
      ..writeln('  R maybeMap<R>({')
      ..writeAll(entries.map((e) => '    R Function(${e.type} value)? ${e.param},\n'))
      ..writeln('    required R Function() orElse,')
      ..writeln('  }) {')
      ..writeln('    final self = this;')
      ..writeln('    return switch (self) {')
      ..writeAll(entries.map((e) =>
          '      ${e.type}() => ${e.param} != null ? ${e.param}(self) : orElse(),\n'))
      ..writeln('    };')
      ..writeln('  }')
      ..writeln()
      // mapOrNull
      ..writeln('  R? mapOrNull<R>({')
      ..writeAll(entries.map((e) => '    R Function(${e.type} value)? ${e.param},\n'))
      ..writeln('  }) {')
      ..writeln('    final self = this;')
      ..writeln('    return switch (self) {')
      ..writeAll(entries.map((e) => '      ${e.type}() => ${e.param}?.call(self),\n'))
      ..writeln('    };')
      ..writeln('  }')
      ..writeln('}');
    return b.toString();
  }

  /// `PipelineState` -> `Pipeline`, `BoardEvent` -> `Board`.
  String _stem(String base) {
    for (final suffix in const ['State', 'Event']) {
      if (base.endsWith(suffix) && base.length > suffix.length) {
        return base.substring(0, base.length - suffix.length);
      }
    }
    return base;
  }

  /// Quita el prefijo común con la base. Prueba el stem completo y luego
  /// sus palabras finales: `PipelineEditor` -> `PipelineEditor`, `Editor`.
  /// `PipelineLoaded` -> `loaded`, `EditorSaved` -> `saved`.
  String _paramName(String type, String stem) {
    final words = RegExp(r'[A-Z][a-z0-9]*').allMatches(stem).map((m) => m[0]!).toList();
    var name = type;
    for (var k = 0; k < words.length; k++) {
      final prefix = words.sublist(k).join();
      if (type.startsWith(prefix) && type.length > prefix.length) {
        name = type.substring(prefix.length);
        break;
      }
    }
    name = name.replaceFirst(RegExp(r'^_+'), '');
    name = name[0].toLowerCase() + name.substring(1);
    return _reserved.contains(name) ? '${name}_' : name;
  }

  static const _reserved = {
    'default', 'new', 'switch', 'case', 'class', 'is', 'in', 'if', 'else',
    'for', 'while', 'do', 'return', 'null', 'true', 'false', 'this', 'super',
    'var', 'final', 'const', 'void', 'enum', 'try', 'catch', 'throw',
  };
}
