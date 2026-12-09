import 'package:material_ui/material_ui.dart';

/// Spacing and size tokens (values from the Figma frames). Widgets read them
/// with `context.spacing` so no layout number is hard-coded inside a widget.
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
    this.cardPadding = 14,
    this.pillPaddingH = 10,
    this.pillPaddingV = 5,
    this.buttonPaddingH = 28,
    this.buttonPaddingV = 12,
    this.iconTile = 40,
    this.stateIcon = 96,
    this.stateTextWidth = 280,
    this.skeletonLineLong = 200,
    this.skeletonLineShort = 120,
    this.skeletonLineHeight = 14,
    this.skeletonLineHeightSmall = 12,
    this.borderThin = 1,
    this.borderThick = 2,
    this.minTapTarget = 48,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;

  /// Horizontal padding of the screen.
  final double screen;

  /// Gap between notice cards.
  final double listGap;

  /// Inner padding of a notice card.
  final double cardPadding;

  /// Padding inside chips, badges and the NEW label.
  final double pillPaddingH;
  final double pillPaddingV;

  /// Padding inside the big pill button (Retry).
  final double buttonPaddingH;
  final double buttonPaddingV;

  /// Square category tile on each card (40×40).
  final double iconTile;

  /// Round illustration on the empty and error views (96×96).
  final double stateIcon;

  /// Max width of the text on the empty and error views.
  final double stateTextWidth;

  /// Skeleton bar sizes.
  final double skeletonLineLong;
  final double skeletonLineShort;
  final double skeletonLineHeight;
  final double skeletonLineHeightSmall;

  /// Card borders: read cards use thin, unread cards use thick (accent).
  final double borderThin;
  final double borderThick;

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

  /// Notice cards and skeleton cards.
  final double card;

  /// Category icon tile and snackbar.
  final double tile;

  /// Chips, badges and pill buttons.
  final double pill;

  @override
  AppRadii copyWith() => this;

  @override
  AppRadii lerp(AppRadii? other, double t) => this;
}
