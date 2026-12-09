import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Builds the light and dark [ThemeData] from our design tokens.
abstract final class AppTheme {
  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    const radii = AppRadii();
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.danger,
      onError: c.onPrimary,
      surface: c.surface,
      onSurface: c.text,
      outline: c.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: _textTheme(c),
      scaffoldBackgroundColor: c.bg,
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.snack,
        contentTextStyle: TextStyle(color: c.onSnack),
        actionTextColor: c.danger, // RETRY in Figma
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radii.tile),
        ),
      ),
      extensions: [c, const AppSpacing(), radii],
    );
  }

  /// Type scale from the Figma frames. Each style says where it is used.
  static TextTheme _textTheme(AppColors c) {
    TextStyle style(double size, FontWeight weight, Color color) =>
        TextStyle(fontSize: size, fontWeight: weight, color: color);

    return TextTheme(
      headlineLarge: style(30, FontWeight.w700, c.text), // screen title
      headlineSmall: style(22, FontWeight.w700, c.text), // empty/error title
      titleMedium: style(16, FontWeight.w400, c.text), // card title
      titleSmall: style(12, FontWeight.w600, c.text), // badge, EN | BN pill
      bodyLarge: style(15, FontWeight.w400, c.text), // notice body, state text
      bodyMedium: style(14, FontWeight.w400, c.text), // subtitle, actions
      bodySmall: style(13, FontWeight.w400, c.muted), // card meta line
      labelLarge: style(15, FontWeight.w600, c.text), // pill buttons
      labelMedium: style(13, FontWeight.w500, c.text), // filter chips
      labelSmall: style(11, FontWeight.w700, c.text), // NEW label
    );
  }
}

/// Animation timings, kept short so the UI feels instant.
abstract final class AppDurations {
  /// Card expanding / collapsing in place.
  static const expand = Duration(milliseconds: 200);
}

/// Short access to the tokens inside widgets: `context.colors.primary`.
extension ThemeTokens on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppRadii get radii => Theme.of(this).extension<AppRadii>()!;
}
