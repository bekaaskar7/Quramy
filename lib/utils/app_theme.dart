import 'package:material_ui/material_ui.dart';

import '../models/verdict.dart';

/// Стиль «этикетка»: тёмно-фиолетовая типографика, толстые линейки и рамки,
/// как на упаковке. Яркий цвет оставлен только для вердикта.
abstract final class AppTheme {
  static const ink = Color(0xFF24124D);
  static const paper = Color(0xFFF5F2FB);
  static const night = Color(0xFF130A2A);

  static final light = _build(Brightness.light, ink, paper, Colors.white);
  static final dark = _build(
    Brightness.dark,
    const Color(0xFFE9E2FF),
    night,
    const Color(0xFF1F1340),
  );

  static ThemeData _build(Brightness b, Color fg, Color bg, Color card) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5B2BD9),
      brightness: b,
    ).copyWith(
      primary: fg,
      onPrimary: bg,
      surface: bg,
      onSurface: fg,
      surfaceContainerLow: card,
      secondaryContainer: fg,
      onSecondaryContainer: bg,
      outline: fg,
    );
    final border = BorderSide(color: fg, width: 1.5);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(6));
    final field = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: border,
    );
    const label = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: fg,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: fg,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
      dividerTheme: DividerThemeData(color: fg),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(shape: shape, side: border),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        shape: shape.copyWith(side: border),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: field,
        enabledBorder: field,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: shape,
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: shape,
          side: border,
          textStyle: label,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: fg,
        checkmarkColor: bg,
        side: border,
        shape: shape,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: fg,
        indicatorShape: shape,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: fg,
        foregroundColor: bg,
        shape: shape,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

extension VerdictStyle on VerdictLevel {
  /// Белый текст читается на каждом из этих цветов (контраст от 4,5).
  Color get color => switch (this) {
        VerdictLevel.danger => const Color(0xFFC8102E),
        VerdictLevel.traces => const Color(0xFFA85200),
        VerdictLevel.limit => const Color(0xFFB3390F),
        VerdictLevel.unknown => const Color(0xFF55606E),
        VerdictLevel.clear => const Color(0xFF137A4B),
      };

  /// Значок дублирует цвет для тех, кто плохо различает красный и зелёный.
  IconData get icon => switch (this) {
        VerdictLevel.danger => Icons.block,
        VerdictLevel.traces => Icons.warning_amber_rounded,
        VerdictLevel.limit => Icons.arrow_circle_up,
        VerdictLevel.unknown => Icons.help_outline,
        VerdictLevel.clear => Icons.check_circle_outline,
      };
}
