import 'package:material_ui/material_ui.dart';

/// Every colour and text style the screens use, for both themes.
///
/// Read it in a widget with `context.style`, for example
/// `context.style.card` or `context.style.heading`.
@immutable
class AppStyle extends ThemeExtension<AppStyle> {
  const AppStyle({
    required this.background,
    required this.card,
    required this.text,
    required this.mutedText,
    required this.inputBorder,
    required this.accent,
    required this.onAccent,
    required this.mint,
    required this.onMint,
    required this.track,
    required this.selectedSegment,
    required this.glassBorder,
    required this.error,
  });

  static const AppStyle light = AppStyle(
    background: Color(0xFFF1F5F3),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF10201B),
    mutedText: Color(0xFF4A5B54),
    inputBorder: Color(0xFF7C8F87),
    accent: brandGreen,
    onAccent: Color(0xFFFFFFFF),
    mint: Color(0xFFD9EAE2),
    onMint: darkGreen,
    track: Color(0xFFDDE7E2),
    selectedSegment: Color(0xFFFFFFFF),
    glassBorder: Color(0x99FFFFFF),
    error: Color(0xFFB3261E),
  );

  static const AppStyle dark = AppStyle(
    background: Color(0xFF0E1613),
    card: Color(0xFF18231F),
    text: Color(0xFFE6EFEB),
    mutedText: Color(0xFFA3B5AD),
    inputBorder: Color(0xFF6B7F77),
    accent: Color(0xFF6FD1AE),
    onAccent: Color(0xFF0E1613),
    mint: Color(0xFF1F3A31),
    onMint: Color(0xFFBFE6D6),
    track: Color(0xFF2A3833),
    selectedSegment: Color(0xFF45574F),
    glassBorder: Color(0x1FFFFFFF),
    error: Color(0xFFFFB4AB),
  );

  // Same in both themes: brand surfaces and what sits on them.
  static const Color brandGreen = Color(0xFF0B5D46);
  static const Color darkGreen = Color(0xFF084432);
  static const Color onGreen = Color(0xFFFFFFFF);
  static const Color onGreenMuted = Color(0xFFD9EAE2);
  static const Color trackOnGreen = Color(0xFFDDE7E2);
  static const Color pausedBar = Color(0xFF9DB8AD);
  static const Color yellow = Color(0xFFFFD23F);
  static const Color onYellow = Color(0xFF10201B);

  final Color background;
  final Color card;
  final Color text;
  final Color mutedText;
  final Color inputBorder;

  /// Green for text, icons and focus. Lighter in the dark theme.
  final Color accent;
  final Color onAccent;

  /// Soft green fill, and the text or icon on it.
  final Color mint;
  final Color onMint;

  /// Dividers and the background of switches.
  final Color track;
  final Color selectedSegment;

  /// Edge of the see-through bottom bar.
  final Color glassBorder;
  final Color error;

  /// Add the Readex Pro files to pubspec.yaml to use this font.
  static const String fontFamily = 'ReadexPro';

  TextStyle get screenTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: text,
  );

  TextStyle get heading => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: text,
  );

  TextStyle get itemTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: text,
  );

  TextStyle get body => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: text,
  );

  TextStyle get muted => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: mutedText,
  );

  /// Has no colour: each button sets its own.
  TextStyle get button => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  @override
  AppStyle copyWith({
    Color? background,
    Color? card,
    Color? text,
    Color? mutedText,
    Color? inputBorder,
    Color? accent,
    Color? onAccent,
    Color? mint,
    Color? onMint,
    Color? track,
    Color? selectedSegment,
    Color? glassBorder,
    Color? error,
  }) {
    return AppStyle(
      background: background ?? this.background,
      card: card ?? this.card,
      text: text ?? this.text,
      mutedText: mutedText ?? this.mutedText,
      inputBorder: inputBorder ?? this.inputBorder,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      mint: mint ?? this.mint,
      onMint: onMint ?? this.onMint,
      track: track ?? this.track,
      selectedSegment: selectedSegment ?? this.selectedSegment,
      glassBorder: glassBorder ?? this.glassBorder,
      error: error ?? this.error,
    );
  }

  @override
  AppStyle lerp(AppStyle? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppStyle(
      background: mix(background, other.background),
      card: mix(card, other.card),
      text: mix(text, other.text),
      mutedText: mix(mutedText, other.mutedText),
      inputBorder: mix(inputBorder, other.inputBorder),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      mint: mix(mint, other.mint),
      onMint: mix(onMint, other.onMint),
      track: mix(track, other.track),
      selectedSegment: mix(selectedSegment, other.selectedSegment),
      glassBorder: mix(glassBorder, other.glassBorder),
      error: mix(error, other.error),
    );
  }
}

extension AppStyleContext on BuildContext {
  /// Colours and text styles of the theme that is showing now.
  AppStyle get style => Theme.of(this).extension<AppStyle>()!;
}
