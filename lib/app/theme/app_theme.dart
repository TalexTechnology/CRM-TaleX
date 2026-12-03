import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Tx.petrol,
      primary: Tx.petrol,
      onPrimary: Colors.white,
      error: Tx.crimson,
      surface: Tx.paper,
      onSurface: Tx.ink,
      outline: Tx.line,
      outlineVariant: Tx.line,
    ),
    scaffoldBackgroundColor: Tx.fog,
  );

  TextStyle display(double size, FontWeight w, {double spacing = -0.4}) =>
      GoogleFonts.getFont(Tx.display, fontSize: size, fontWeight: w, letterSpacing: spacing, color: Tx.ink, height: 1.1);

  final body = GoogleFonts.getTextTheme(Tx.body, base.textTheme).apply(
    bodyColor: Tx.ink,
    displayColor: Tx.ink,
  );

  final text = body.copyWith(
    displaySmall: display(36, FontWeight.w700, spacing: -1),
    headlineMedium: display(30, FontWeight.w700, spacing: -0.8),
    headlineSmall: display(22, FontWeight.w700, spacing: -0.5),
    titleLarge: display(18, FontWeight.w600),
    titleMedium: body.titleMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
    titleSmall: body.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
    bodyMedium: body.bodyMedium?.copyWith(fontSize: 14, height: 1.45),
    bodySmall: body.bodySmall?.copyWith(fontSize: 12.5, color: Tx.inkSoft, height: 1.4),
    labelLarge: body.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
    labelMedium: body.labelMedium?.copyWith(fontWeight: FontWeight.w500, fontSize: 12.5, color: Tx.inkSoft),
  );

  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Tx.r1),
    borderSide: const BorderSide(color: Tx.line),
  );

  return base.copyWith(
    textTheme: text,
    dividerTheme: const DividerThemeData(color: Tx.line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(borderSide: const BorderSide(color: Tx.petrol, width: 1.6)),
      errorBorder: outline.copyWith(borderSide: const BorderSide(color: Tx.crimson)),
      labelStyle: text.labelMedium,
      hintStyle: text.bodyMedium?.copyWith(color: Tx.inkSoft.withValues(alpha: .7)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Tx.petrol,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r1)),
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Tx.ink,
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        side: const BorderSide(color: Tx.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r1)),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Tx.petrol,
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r1)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: Tx.inkSoft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r1)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Tx.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r3)),
      titleTextStyle: text.headlineSmall,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Tx.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r1)),
      width: 420,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : Tx.inkSoft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Tx.petrol : Tx.line),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: Tx.ink, borderRadius: BorderRadius.circular(Tx.r1)),
      textStyle: text.bodySmall?.copyWith(color: Colors.white),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Tx.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r2)),
    ),
  );
}
