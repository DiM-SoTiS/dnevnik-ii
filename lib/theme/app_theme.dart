import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kThemeModePrefKey = 'app_theme_mode';

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    Future.microtask(_loadSaved);
    return ThemeMode.system;
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kThemeModePrefKey);
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (state != mode) {
      state = mode;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_kThemeModePrefKey, value);
  }
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color scaffoldBg;
  final Color cardSurface;
  final Color cardBorder;
  final Color cardShadow;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentCoral;
  final Color accentSky;
  final Color offlineBg;
  final Color offlineAccent;
  final Color moodBg;
  final Color moodText;
  final Color tagBg;
  final Color tagText;
  final Color questionBg;
  final Color questionBorder;
  final Color questionText;
  final Color questionIcon;
  final Color inputFill;
  final Color navBg;
  final Color danger;
  final Color warningBg;
  final Color warningBorder;
  final Color warningText;
  final Color spoilerBg;
  final Color spoilerDots;

  const AppPalette({
    required this.scaffoldBg,
    required this.cardSurface,
    required this.cardBorder,
    required this.cardShadow,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentCoral,
    required this.accentSky,
    required this.offlineBg,
    required this.offlineAccent,
    required this.moodBg,
    required this.moodText,
    required this.tagBg,
    required this.tagText,
    required this.questionBg,
    required this.questionBorder,
    required this.questionText,
    required this.questionIcon,
    required this.inputFill,
    required this.navBg,
    required this.danger,
    required this.warningBg,
    required this.warningBorder,
    required this.warningText,
    required this.spoilerBg,
    required this.spoilerDots,
  });

  static const light = AppPalette(
    scaffoldBg: Color(0xFFF6F1E9),
    cardSurface: Color(0xFFFFFDF9),
    cardBorder: Color(0xFFEDE5D8),
    cardShadow: Color(0x0F000000),
    textPrimary: Color(0xFF231F1D),
    textSecondary: Color(0xFF7A726B),
    accentCoral: Color(0xFFE86F51),
    accentSky: Color(0xFF5B9BD5),
    offlineBg: Color(0xFFEDF5EF),
    offlineAccent: Color(0xFF2E8B57),
    moodBg: Color(0xFFFCECE7),
    moodText: Color(0xFFC8553D),
    tagBg: Color(0xFFEFE9DF),
    tagText: Color(0xFF5E564F),
    questionBg: Color(0xFFFDEEE4),
    questionBorder: Color(0xFFF4DAC8),
    questionText: Color(0xFF3D2E27),
    questionIcon: Color(0xFF8C5A3C),
    inputFill: Color(0xFFF6F1E9),
    navBg: Color(0xE6FFFDF9),
    danger: Color(0xFFD94848),
    warningBg: Color(0xFFFEF3C7),
    warningBorder: Color(0xFFF59E0B),
    warningText: Color(0xFF92400E),
    spoilerBg: Color(0xFFE5DDD0),
    spoilerDots: Color(0xFF9E9285),
  );

  static const dark = AppPalette(
    scaffoldBg: Color(0xFF141210),
    cardSurface: Color(0xFF1F1C19),
    cardBorder: Color(0xFF2E2925),
    cardShadow: Color(0x33000000),
    textPrimary: Color(0xFFF5EFE6),
    textSecondary: Color(0xFFA39A91),
    accentCoral: Color(0xFFEB7B5E),
    accentSky: Color(0xFF6AAAE4),
    offlineBg: Color(0xFF182920),
    offlineAccent: Color(0xFF34D399),
    moodBg: Color(0xFF2E221F),
    moodText: Color(0xFFF29B82),
    tagBg: Color(0xFF2A2521),
    tagText: Color(0xFFC7BEB4),
    questionBg: Color(0xFF2A211B),
    questionBorder: Color(0xFF423228),
    questionText: Color(0xFFF3DCC8),
    questionIcon: Color(0xFFD99B72),
    inputFill: Color(0xFF181512),
    navBg: Color(0xE61F1C19),
    danger: Color(0xFFF87171),
    warningBg: Color(0xFF2E2412),
    warningBorder: Color(0xFFB45309),
    warningText: Color(0xFFFDE68A),
    spoilerBg: Color(0xFF332D27),
    spoilerDots: Color(0xFF7D7268),
  );

  List<BoxShadow> get softShadow => [
        BoxShadow(
          color: cardShadow,
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  @override
  AppPalette copyWith({Color? scaffoldBg}) => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accentCoral: Color.lerp(accentCoral, other.accentCoral, t)!,
      accentSky: Color.lerp(accentSky, other.accentSky, t)!,
      offlineBg: Color.lerp(offlineBg, other.offlineBg, t)!,
      offlineAccent: Color.lerp(offlineAccent, other.offlineAccent, t)!,
      moodBg: Color.lerp(moodBg, other.moodBg, t)!,
      moodText: Color.lerp(moodText, other.moodText, t)!,
      tagBg: Color.lerp(tagBg, other.tagBg, t)!,
      tagText: Color.lerp(tagText, other.tagText, t)!,
      questionBg: Color.lerp(questionBg, other.questionBg, t)!,
      questionBorder: Color.lerp(questionBorder, other.questionBorder, t)!,
      questionText: Color.lerp(questionText, other.questionText, t)!,
      questionIcon: Color.lerp(questionIcon, other.questionIcon, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      spoilerBg: Color.lerp(spoilerBg, other.spoilerBg, t)!,
      spoilerDots: Color.lerp(spoilerDots, other.spoilerDots, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light, AppPalette.light);
  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.accentCoral,
      onPrimary: Colors.white,
      secondary: p.accentSky,
      onSecondary: Colors.white,
      error: p.danger,
      onError: Colors.white,
      surface: p.cardSurface,
      onSurface: p.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: p.scaffoldBg,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: p.cardBorder,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? p.textPrimary : p.cardSurface,
        contentTextStyle: TextStyle(
          color: isLight ? Colors.white : p.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      extensions: [p],
    );
  }
}
