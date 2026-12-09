import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';

/// Swipe a card left or right to flip read / unread (bonus feature).
///
/// Uses [Dismissible] only for the gesture and the coloured background:
/// `confirmDismiss` runs the action and returns false, so the card never
/// leaves the list. Screen readers get the same action as a custom action.
class SwipeToRead extends StatelessWidget {
  const SwipeToRead({
    super.key,
    required this.id,
    required this.isRead,
    required this.onSwipe,
    required this.child,
  });

  final String id;
  final bool isRead;
  final VoidCallback onSwipe;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = (isRead ? 'swipe.markUnread' : 'swipe.markRead').tr();
    return Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: label): onSwipe},
      child: Dismissible(
        key: ValueKey('swipe-$id'),
        confirmDismiss: (_) async {
          onSwipe();
          return false; // keep the card in the list
        },
        background: _SwipeBackground(
          label: label,
          isRead: isRead,
          alignment: AlignmentDirectional.centerStart,
        ),
        secondaryBackground: _SwipeBackground(
          label: label,
          isRead: isRead,
          alignment: AlignmentDirectional.centerEnd,
        ),
        child: child,
      ),
    );
  }
}

/// Tinted strip with an icon and "Mark read" / "Mark unread" under the card.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.label,
    required this.isRead,
    required this.alignment,
  });

  final String label;
  final bool isRead;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: colors.primary);

    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: context.spacing.xl),
      decoration: BoxDecoration(
        color: colors.primaryTint,
        borderRadius: BorderRadius.circular(context.radii.card),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRead ? Icons.mark_email_unread_outlined : Icons.done_all,
            color: colors.primary,
          ),
          SizedBox(width: context.spacing.sm),
          Text(label, style: style),
        ],
      ),
    );
  }
}
