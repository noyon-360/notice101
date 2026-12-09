import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/pill.dart';
import '../domain/notice.dart';

/// The part of a card that appears when it is open: a divider, the full
/// text and the "Mark unread" action (Figma: 2 · Notice opened).
class NoticeCardBody extends StatelessWidget {
  const NoticeCardBody({
    super.key,
    required this.notice,
    required this.onMarkUnread,
  });

  final Notice notice;
  final VoidCallback onMarkUnread;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: spacing.md),
        Container(height: spacing.borderThin, color: colors.border),
        SizedBox(height: spacing.md),
        Text(notice.body(context.locale.languageCode), style: text.bodyLarge),
        if (notice.isRead) ...[
          SizedBox(height: spacing.xs),
          PillButton(
            onTap: onMarkUnread,
            background: colors.surface,
            borderColor: colors.border,
            child: Text(
              'card.markUnread'.tr(),
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ],
    );
  }
}
