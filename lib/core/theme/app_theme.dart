import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme configuration based on Ajiriwa branding guidelines
class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // Brand Colors
  static const Color primaryColor = Color(0xFF10B981); // Emerald Green
  static const Color primaryDarkColor = Color(0xFF059669); // Dark variant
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

  /// Light theme configuration
  static ThemeData lightTheme() {
    final base = GoogleFonts.nunitoTextTheme().apply(bodyColor: darkGray, displayColor: darkGray);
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

    return ThemeData(
      useMaterial3: true,
      textTheme: textTheme,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        onPrimary: white,
        primaryContainer: primaryColor.withOpacity(0.1),
        onPrimaryContainer: primaryDarkColor,
        secondary: primaryDarkColor,
        onSecondary: white,
        error: Colors.red.shade700,
        surface: white,
        onSurface: darkGray,
        outlineVariant: border,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: white,
        foregroundColor: darkGray,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: darkGray),
        shape: const Border(bottom: BorderSide(color: border)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: white,
          disabledBackgroundColor: border,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          elevation: 0,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: spacing),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryDarkColor,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: primaryColor, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          padding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: spacing),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryDarkColor,
          minimumSize: const Size(0, 44),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: spacing),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(horizontal: spacingMedium, vertical: 14),
        hintStyle: TextStyle(color: lightGray.withOpacity(0.8)),
        border: OutlineInputBorder(borderRadius: radius, borderSide: const BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: const BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: Colors.red.shade700)),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: Colors.red.shade700, width: 1.5),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: spacingMedium, vertical: 2),
        iconColor: darkGray,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: primaryColor.withOpacity(0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? primaryDarkColor : lightGray,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected) ? primaryDarkColor : lightGray,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primaryDarkColor,
        unselectedLabelColor: lightGray,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        indicatorColor: primaryColor,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: border,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primaryColor.withOpacity(0.08),
        disabledColor: lightGray.withOpacity(0.1),
        selectedColor: primaryColor.withOpacity(0.18),
        secondarySelectedColor: primaryDarkColor,
        padding: const EdgeInsets.symmetric(horizontal: spacing, vertical: spacingSmall),
        shape: const StadiumBorder(),
        side: BorderSide.none,
        labelStyle: const TextStyle(color: darkGray, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: white),
        brightness: Brightness.light,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? white : Colors.grey.shade500,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : Colors.grey.shade300,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: const BorderSide(color: lightGray, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : Colors.transparent,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primaryColor : lightGray,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primaryColor),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: darkGray,
        contentTextStyle: const TextStyle(color: white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      ),
    );
  }

  /// Dark theme configuration (optional)
  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme),
      colorScheme: ColorScheme.dark(
        primary: primaryColor,
        onPrimary: white,
        primaryContainer: primaryColor.withOpacity(0.2),
        onPrimaryContainer: white,
        secondary: primaryDarkColor,
        onSecondary: white,
        error: Colors.red.shade300,
        background: const Color(0xFF121212),
        surface: const Color(0xFF1E1E1E),
        onSurface: Colors.grey.shade300,
      ),
      // Other theme configurations would be similar to light theme but adapted for dark mode
    );
  }
}
