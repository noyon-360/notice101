import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Centered message used for the empty and error states
/// (Figma: 5 · Empty and 6 · Error). A round tinted icon, a title,
/// a short explanation and an optional action button (e.g. Retry).
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.all(spacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: spacing.stateIcon,
            height: spacing.stateIcon,
            decoration: BoxDecoration(
              color: colors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: spacing.stateIcon / 2),
          ),
          SizedBox(height: spacing.md),
          Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
          SizedBox(height: spacing.md),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: spacing.stateTextWidth),
            child: Text(
              message,
              style: text.bodyLarge?.copyWith(color: colors.muted),
              textAlign: TextAlign.center,
            ),
          ),
          if (actionLabel != null) ...[
            SizedBox(height: spacing.md),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                textStyle: text.labelLarge,
                minimumSize: Size.square(spacing.minTapTarget),
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.buttonPaddingH,
                  vertical: spacing.buttonPaddingV,
                ),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
