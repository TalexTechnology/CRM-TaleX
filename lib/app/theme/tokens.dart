import 'package:material_ui/material_ui.dart';

import '../../features/pipeline/domain/entities/stage.dart';

/// Paleta TaleX. Pocas piezas, cada una con un trabajo.
abstract final class Tx {
  static const ink = Color(0xFF16202B); // texto, barra lateral
  static const inkSoft = Color(0xFF55606E); // texto secundario
  static const line = Color(0xFFD3DAE1); // bordes
  static const fog = Color(0xFFE9EDF1); // fondo de trabajo
  static const paper = Color(0xFFFBFCFD); // superficies
  static const petrol = Color(0xFF0F4C5C); // acción primaria, etapas abiertas
  static const petrolTint = Color(0xFFDCE9EC);
  static const crimson = Color(0xFFB3264A); // en riesgo / error
  static const crimsonTint = Color(0xFFF6E1E6);
  static const brass = Color(0xFFA87B22); // ganado
  static const brassTint = Color(0xFFF3EAD6);
  static const pulse = Color(0xFF2BB39A); // reglas corriendo

  static const display = 'Bricolage Grotesque';
  static const body = 'IBM Plex Sans';

  static const r1 = 6.0; // controles
  static const r2 = 10.0; // tarjetas
  static const r3 = 16.0; // paneles y diálogos

  static const tabular = [FontFeature.tabularFigures()];
}

/// Color de una etapa según su significado.
({Color strong, Color tint}) stageColors(StageKind kind) => switch (kind) {
      StageKind.open => (strong: Tx.petrol, tint: Tx.petrolTint),
      StageKind.risk => (strong: Tx.crimson, tint: Tx.crimsonTint),
      StageKind.won => (strong: Tx.brass, tint: Tx.brassTint),
      StageKind.lost => (strong: Tx.inkSoft, tint: const Color(0xFFE3E6EA)),
    };
