import 'package:material_ui/material_ui.dart';

/// Colour tokens from the Figma collection "Notice101 Colors" (Light/Dark),
/// mapped 1:1. Widgets read them with `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.primary,
    required this.primaryTint,
    required this.text,
    required this.muted,
    required this.danger,
    required this.border,
    required this.onPrimary,
    required this.skeleton,
    required this.snack,
    required this.onSnack,
  });

  final Color bg;
  final Color surface;
  final Color primary;
  final Color primaryTint;
  final Color text;
  final Color muted;
  final Color danger;
  final Color border;
  final Color onPrimary;
  final Color skeleton;
  final Color snack;
  final Color onSnack;

  /// Read cards fade back so unread ones stand out (Figma: 72% opacity).
  static const readOpacity = 0.72;

  static const light = AppColors(
    bg: Color(0xFFF4FAFC),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF0891B2),
    primaryTint: Color(0xFFE6F6FA),
    text: Color(0xFF0F2530),
    muted: Color(0xFF5B7380),
    danger: Color(0xFFE5484D),
    border: Color(0xFFD5E6EC),
    onPrimary: Color(0xFFFFFFFF),
    skeleton: Color(0xFFE1EEF2),
    snack: Color(0xFF0F2530),
    onSnack: Color(0xFFFFFFFF),
  );

  // skeleton, snack and onSnack are not used on any dark Figma frame;
  // the values below are derived (inverse snackbar, skeleton one step above surface).
  static const dark = AppColors(
    bg: Color(0xFF0B1A22),
    surface: Color(0xFF12262F),
    primary: Color(0xFF2BC0DE),
    primaryTint: Color(0xFF13353F),
    text: Color(0xFFE8F3F6),
    muted: Color(0xFF8FA7B2),
    danger: Color(0xFFFF7075),
    border: Color(0xFF21414C),
    onPrimary: Color(0xFF06222B),
    skeleton: Color(0xFF1B3540),
    snack: Color(0xFFE8F3F6),
    onSnack: Color(0xFF0F2530),
  );

  @override
  AppColors copyWith({
    Color? bg,
    Color? surface,
    Color? primary,
    Color? primaryTint,
    Color? text,
    Color? muted,
    Color? danger,
    Color? border,
    Color? onPrimary,
    Color? skeleton,
    Color? snack,
    Color? onSnack,
  }) {
    return AppColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      primary: primary ?? this.primary,
      primaryTint: primaryTint ?? this.primaryTint,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      danger: danger ?? this.danger,
      border: border ?? this.border,
      onPrimary: onPrimary ?? this.onPrimary,
      skeleton: skeleton ?? this.skeleton,
      snack: snack ?? this.snack,
      onSnack: onSnack ?? this.onSnack,
    );
  }

  /// Smoothly blends colours when the theme switches between light and dark.
  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      border: Color.lerp(border, other.border, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      snack: Color.lerp(snack, other.snack, t)!,
      onSnack: Color.lerp(onSnack, other.onSnack, t)!,
    );
  }
}
