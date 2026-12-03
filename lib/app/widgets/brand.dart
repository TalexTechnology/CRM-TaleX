import 'package:material_ui/material_ui.dart';

/// Logos de TaleX (carpeta assets/).
abstract final class Brand {
  static const _mark = 'assets/t_fondo_claro-2.png';
  static const _markDark = 'assets/t_fondo_oscuro-2.png';
  static const _wordmark = 'assets/talex_logo_horizontal_trimmed.png';
  static const _wordmarkDark = 'assets/talex_logo_horizontal_fondo_oscuro_trimmed.png';

  /// Solo la "T". [onDark] = para fondos oscuros.
  static Widget mark({double size = 32, bool onDark = false}) => Image.asset(
        onDark ? _markDark : _mark,
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'TaleX',
      );

  /// "T + TALEX" horizontal.
  static Widget wordmark({double height = 32, bool onDark = false}) => Image.asset(
        onDark ? _wordmarkDark : _wordmark,
        height: height,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'TaleX',
      );
}
