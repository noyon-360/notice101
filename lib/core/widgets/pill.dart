import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// The rounded "pill" shape used by the unread badge, filter chips,
/// the EN | BN toggle and the NEW label. Purely visual: wrap it to make it tap.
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
