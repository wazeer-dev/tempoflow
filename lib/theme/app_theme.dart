import 'package:material_ui/material_ui.dart';

class TempoPalette extends ThemeExtension<TempoPalette> {
  final Color surfaceCard;
  final Color surfaceSubtle;
  final Color borderSubtle;
  final Color emerald;
  final Color emeraldContainer;
  final Color indigo;
  final Color indigoContainer;
  final Color textPrimary;
  final Color textSecondary;
  final Color danger;
  final Color dangerContainer;
  final Color warning;

  const TempoPalette({
    required this.surfaceCard,
    required this.surfaceSubtle,
    required this.borderSubtle,
    required this.emerald,
    required this.emeraldContainer,
    required this.indigo,
    required this.indigoContainer,
    required this.textPrimary,
    required this.textSecondary,
    required this.danger,
    required this.dangerContainer,
    required this.warning,
  });

  static const light = TempoPalette(
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEEF2F7),
    borderSubtle: Color(0xFFE2E8F0),
    emerald: Color(0xFF059669),
    emeraldContainer: Color(0xFFECFDF5),
    indigo: Color(0xFF4F46E5),
    indigoContainer: Color(0xFFEEF2FF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    danger: Color(0xFFDC2626),
    dangerContainer: Color(0xFFFEF2F2),
    warning: Color(0xFFD97706),
  );

  static const dark = TempoPalette(
    surfaceCard: Color(0xFF131C31),
    surfaceSubtle: Color(0xFF1B2740),
    borderSubtle: Color(0xFF23304A),
    emerald: Color(0xFF34D399),
    emeraldContainer: Color(0xFF064E3B),
    indigo: Color(0xFF818CF8),
    indigoContainer: Color(0xFF1E1B4B),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    danger: Color(0xFFF87171),
    dangerContainer: Color(0xFF450A0A),
    warning: Color(0xFFFBBF24),
  );

  @override
  TempoPalette copyWith({
    Color? surfaceCard,
    Color? surfaceSubtle,
    Color? borderSubtle,
    Color? emerald,
    Color? emeraldContainer,
    Color? indigo,
    Color? indigoContainer,
    Color? textPrimary,
    Color? textSecondary,
    Color? danger,
    Color? dangerContainer,
    Color? warning,
  }) {
    return TempoPalette(
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      emerald: emerald ?? this.emerald,
      emeraldContainer: emeraldContainer ?? this.emeraldContainer,
      indigo: indigo ?? this.indigo,
      indigoContainer: indigoContainer ?? this.indigoContainer,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      warning: warning ?? this.warning,
    );
  }

  @override
  TempoPalette lerp(ThemeExtension<TempoPalette>? other, double t) {
    if (other is! TempoPalette) return this;
    return TempoPalette(
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldContainer:
          Color.lerp(emeraldContainer, other.emeraldContainer, t)!,
      indigo: Color.lerp(indigo, other.indigo, t)!,
      indigoContainer: Color.lerp(indigoContainer, other.indigoContainer, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension TempoThemeExt on BuildContext {
  TempoPalette get palette =>
      Theme.of(this).extension<TempoPalette>() ?? TempoPalette.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  static ThemeData buildLight() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF4F46E5),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFEEF2FF),
      onPrimaryContainer: Color(0xFF312E81),
      secondary: Color(0xFF059669),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFECFDF5),
      onSecondaryContainer: Color(0xFF065F46),
      error: Color(0xFFDC2626),
      onError: Color(0xFFFFFFFF),
      surface: Color(0xFFF5F7FB),
      onSurface: Color(0xFF0F172A),
      onSurfaceVariant: Color(0xFF64748B),
      outline: Color(0xFFCBD5E1),
      outlineVariant: Color(0xFFE2E8F0),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      extensions: const [TempoPalette.light],
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF5F7FB),
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEEF2FF),
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? const Color(0xFF4F46E5)
                : const Color(0xFF64748B),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? const Color(0xFF4F46E5)
                : const Color(0xFF64748B),
            size: 24,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: const Color(0xFF4F46E5),
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData buildDark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF818CF8),
      onPrimary: Color(0xFF0F172A),
      primaryContainer: Color(0xFF1E1B4B),
      onPrimaryContainer: Color(0xFFE0E7FF),
      secondary: Color(0xFF34D399),
      onSecondary: Color(0xFF052E16),
      secondaryContainer: Color(0xFF064E3B),
      onSecondaryContainer: Color(0xFFA7F3D0),
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      surface: Color(0xFF0B1120),
      onSurface: Color(0xFFF8FAFC),
      onSurfaceVariant: Color(0xFF94A3B8),
      outline: Color(0xFF334155),
      outlineVariant: Color(0xFF23304A),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0B1120),
      extensions: const [TempoPalette.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B1120),
        foregroundColor: Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF131C31),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF23304A)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0F172A),
        indicatorColor: const Color(0xFF1E1B4B),
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? const Color(0xFF818CF8)
                : const Color(0xFF94A3B8),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? const Color(0xFF818CF8)
                : const Color(0xFF94A3B8),
            size: 24,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1B2740),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF23304A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF818CF8), width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
