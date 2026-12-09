import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// The rounded "pill" shape used by the unread badge, filter chips,
/// the EN | BN toggle and the NEW label. Purely visual: see [PillButton].
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.child,
    required this.background,
    this.borderColor,
  });

  final Widget child;
  final Color background;

  /// Draws a thin outline when set (unselected chips, EN | BN).
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.pillPaddingH,
        vertical: spacing.pillPaddingV,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(context.radii.pill),
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: spacing.borderThin),
      ),
      child: child,
    );
  }
}

/// A tappable [Pill]. The pill stays small like in the design, but an
/// invisible area around it makes the tap target at least 48dp tall.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.child,
    required this.background,
    required this.onTap,
    this.borderColor,
    this.selected,
    this.semanticsLabel,
  });

  final Widget child;
  final Color background;
  final Color? borderColor;
  final VoidCallback? onTap;

  /// For toggle-like pills (filter chips): read out as "selected".
  final bool? selected;

  /// Replaces what screen readers say (otherwise they read the text).
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: GestureDetector(
        onTap: onTap,
        // borderRadius: BorderRadius.circular(context.radii.pill),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.spacing.minTapTarget),
          child: Center(
            widthFactor: 1,
            child: Pill(
              background: background,
              borderColor: borderColor,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
