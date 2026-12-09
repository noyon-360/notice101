import 'package:material_ui/material_ui.dart';

/// Spacing and size tokens. Widgets read them with `context.spacing`
/// so no layout number is hard-coded inside a widget.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.screen = 20,
    this.listGap = 12,
    this.iconTile = 40,
    this.minTapTarget = 48,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;

  /// Horizontal padding of the screen (Figma: 20).
  final double screen;

  /// Gap between notice cards (Figma: 12).
  final double listGap;

  /// Size of the square category icon tile (Figma: 40×40).
  final double iconTile;

  /// Smallest tappable size for accessibility (48dp).
  final double minTapTarget;

  @override
  AppSpacing copyWith() => this;

  // Spacing is the same in light and dark mode, so there is nothing to blend.
  @override
  AppSpacing lerp(AppSpacing? other, double t) => this;
}

/// Corner radius tokens. Widgets read them with `context.radii`.
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii({this.card = 16, this.tile = 12, this.pill = 100});

  /// Notice cards, error and empty panels (Figma: 16).
  final double card;

  /// Category icon tile (Figma: 12).
  final double tile;

  /// Chips, badges and pill buttons (Figma: 100).
  final double pill;

  @override
  AppRadii copyWith() => this;

  @override
  AppRadii lerp(AppRadii? other, double t) => this;
}
