import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme configuration based on Ajiriwa branding guidelines
class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // Brand Colors
  static const Color primaryColor = Color(0xFF10B981); // Emerald Green
  static const Color primaryDarkColor = Color(0xFF059669); // Dark variant
  /// For button fills and green text on light surfaces: white on it is 5.5:1 (the brand green
  /// is only 2.5:1). The brand green stays for icons, progress and the active-tab pill.
  static const Color primaryDeep = Color(0xFF047857);
  /// Amber and red for text on light surfaces (the brighter tones are kept for rings and icons).
  static const Color warningText = Color(0xFFB45309);
  static const Color dangerText = Color(0xFFB91C1C);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFF6B7280);
  static const Color darkGray = Color(0xFF374151);

  // Spacing
  static const double spacing = 8.0;
  static const double spacingSmall = 4.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  static const double spacingXLarge = 32.0;

  // Border Radius
  static const double borderRadius = 8.0;
  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusLarge = 12.0;

  // Elevation
  static const double elevationSmall = 1.0;
  static const double elevationMedium = 2.0;
  static const double elevationLarge = 4.0;

  // Neutral surface tones
  static const Color background = Color(0xFFF7F8FA);
  static const Color border = Color(0xFFE5E7EB);

  // Dark palette (green-tinted neutrals so the brand colour sits naturally on them)
  static const Color _darkBackground = Color(0xFF0E1311);
  static const Color _darkSurface = Color(0xFF161C19);
  static const Color _darkSurfaceHigh = Color(0xFF202823);
  static const Color _darkBorder = Color(0xFF2B3530);
  static const Color _darkText = Color(0xFFE6EAE8);
  static const Color _darkTextMuted = Color(0xFF9BA7A1);
  static const Color _darkAccent = Color(0xFF34D399);

  static ColorScheme _scheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ColorScheme(
      brightness: brightness,
      primary: primaryColor,
      onPrimary: white,
      primaryContainer: primaryColor.withValues(alpha: dark ? 0.2 : 0.1),
      onPrimaryContainer: dark ? _darkAccent : primaryDeep,
      // `secondary` doubles as the accent for green text and icons: the brand green is too dark
      // to read on the dark surfaces, so it is lighter there.
      secondary: dark ? _darkAccent : primaryDeep,
      onSecondary: dark ? const Color(0xFF04130D) : white,
      error: dark ? Colors.red.shade300 : Colors.red.shade700,
      onError: dark ? const Color(0xFF1A0505) : white,
      surface: dark ? _darkSurface : white,
      onSurface: dark ? _darkText : darkGray,
      onSurfaceVariant: dark ? _darkTextMuted : lightGray,
      surfaceContainerHighest: dark ? _darkSurfaceHigh : const Color(0xFFF1F3F5),
      outline: dark ? _darkTextMuted : lightGray,
      outlineVariant: dark ? _darkBorder : border,
    );
  }

  /// Light theme configuration
  static ThemeData lightTheme() => _build(Brightness.light);

  /// Dark theme configuration
  static ThemeData darkTheme() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = _scheme(brightness);
    final base = GoogleFonts.nunitoTextTheme(ThemeData(brightness: brightness).textTheme)
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    // Nunito's default weights are light for headings; give the hierarchy some contrast.
    final textTheme = base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 20),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 17),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
    final radius = BorderRadius.circular(12);
    final hairline = BorderSide(color: scheme.outlineVariant);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      textTheme: textTheme,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? _darkBackground : background,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        shape: Border(bottom: hairline),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: hairline),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDeep,
          foregroundColor: white,
          disabledBackgroundColor: scheme.outlineVariant,
          disabledForegroundColor: scheme.onSurfaceVariant,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          elevation: 0,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: spacing),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.secondary,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: primaryColor, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: spacing),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryDeep,
        foregroundColor: white,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.secondary,
          minimumSize: const Size(0, 44),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: spacing),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: 14),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.8)),
        border: OutlineInputBorder(borderRadius: radius, borderSide: hairline),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: hairline),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: 2),
        iconColor: scheme.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: primaryColor.withValues(alpha: dark ? 0.22 : 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? scheme.secondary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected) ? scheme.secondary : scheme.onSurfaceVariant,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.secondary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        indicatorColor: primaryColor,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: scheme.outlineVariant,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primaryColor.withValues(alpha: dark ? 0.16 : 0.08),
        disabledColor: scheme.onSurfaceVariant.withValues(alpha: 0.1),
        selectedColor: primaryColor.withValues(alpha: dark ? 0.3 : 0.18),
        secondarySelectedColor: scheme.secondary,
        padding: const EdgeInsets.symmetric(horizontal: spacing, vertical: spacingSmall),
        shape: const StadiumBorder(),
        side: BorderSide.none,
        labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: white),
        brightness: brightness,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? white : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: BorderSide(color: scheme.onSurfaceVariant, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : Colors.transparent,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : scheme.onSurfaceVariant,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primaryColor),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? _darkSurfaceHigh : darkGray,
        contentTextStyle: TextStyle(color: dark ? _darkText : white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      ),
    );
  }
}
