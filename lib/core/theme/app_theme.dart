import 'package:material_ui/material_ui.dart';

import 'app_style.dart';

class AppTheme {
  const AppTheme._();

  static const double cardRadius = 24;
  static const double buttonRadius = 18;
  static const double pagePadding = 20;

  static ThemeData get light => _build(AppStyle.light, Brightness.light);

  static ThemeData get dark => _build(AppStyle.dark, Brightness.dark);

  static ThemeData _build(AppStyle style, Brightness brightness) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: style.inputBorder),
    );
    return ThemeData(
      useMaterial3: true,
      extensions: [style],
      fontFamily: AppStyle.fontFamily,
      scaffoldBackgroundColor: style.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppStyle.brandGreen,
        brightness: brightness,
        primary: style.accent,
        onPrimary: style.onAccent,
        surface: style.card,
        onSurface: style.text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: style.background,
        foregroundColor: style.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: style.heading,
      ),
      cardTheme: CardThemeData(
        color: style.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: style.card,
        hintStyle: style.muted.copyWith(fontSize: 16),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: style.accent, width: 2),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: style.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: style.error, width: 2),
        ),
        errorStyle: style.muted.copyWith(color: style.error),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: style.card,
        indicatorColor: style.mint,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => style.muted.copyWith(
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? style.accent
                : style.mutedText,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? style.accent
                : style.mutedText,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppStyle.darkGreen,
        contentTextStyle: TextStyle(
          fontFamily: AppStyle.fontFamily,
          fontSize: 14,
          color: AppStyle.onGreen,
        ),
      ),
    );
  }
}
