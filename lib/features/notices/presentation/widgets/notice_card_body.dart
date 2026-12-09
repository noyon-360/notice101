import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pill.dart';
import '../../domain/notice.dart';

/// The part of a card that appears when it is open: a divider, the full
/// text, the attachment chip (if any) and "Mark unread"
/// (Figma: 2 · Notice opened).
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
    final label = text.titleSmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: spacing.md),
        Container(height: spacing.borderThin, color: colors.border),
        SizedBox(height: spacing.md),
        Text(notice.body(context.locale.languageCode), style: text.bodyLarge),
        if (notice.link != null || notice.isRead) ...[
          SizedBox(height: spacing.xs),
          Wrap(
            spacing: spacing.sm,
            children: [
              if (notice.link != null)
                PillButton(
                  semanticsLabel: 'a11y.attachment'.tr(),
                  onTap: () => _copyLink(context, notice.link!),
                  background: colors.primaryTint,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.link,
                        size: label?.fontSize,
                        color: colors.primary,
                      ),
                      SizedBox(width: spacing.xs),
                      Text(
                        'card.attachment'.tr(),
                        style: label?.copyWith(color: colors.primary),
                      ),
                    ],
                  ),
                ),
              if (notice.isRead)
                PillButton(
                  onTap: onMarkUnread,
                  background: colors.surface,
                  borderColor: colors.border,
                  child: Text(
                    'card.markUnread'.tr(),
                    style: label?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// No link-opening package is allowed, so the attachment chip copies the
  /// link and says so.
  Future<void> _copyLink(BuildContext context, String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('snack.linkCopied'.tr())));
  }
}
