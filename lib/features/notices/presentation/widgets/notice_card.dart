import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pill.dart';
import '../../domain/notice.dart';
import 'notice_card_body.dart';
import 'notice_time.dart';

/// One notice in the list. Tap to expand it in place (no detail screen).
///
/// Unread is obvious without relying on colour: bold title + "NEW" label +
/// thick accent border + filled icon tile. Read cards fade back, unless open.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.onMarkUnread,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onMarkUnread;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final unread = !notice.isRead;
    final radius = BorderRadius.circular(context.radii.card);

    return Opacity(
      opacity: unread || expanded ? 1 : AppColors.readOpacity,
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: unread ? colors.primary : colors.border,
            width: unread ? spacing.borderThick : spacing.borderThin,
          ),
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(spacing.cardPadding),
            child: AnimatedSize(
              duration: AppDurations.expand,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CardHeader(notice: notice, expanded: expanded, onTap: onTap),
                  if (expanded)
                    NoticeCardBody(notice: notice, onMarkUnread: onMarkUnread),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tile, title, NEW / ✓ Read and the "2 h ago · Exams" line.
class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.notice,
    required this.expanded,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final lang = context.locale.languageCode;
    final unread = !notice.isRead;

    final title = notice.title(lang);
    final category = 'categories.${notice.category.name}'.tr();
    final time = noticeTimeLabel(
      notice.publishedAt,
      now: DateTime.now(),
      languageCode: lang,
    );
    final meta = '$time · $category';
    final a11yKey = unread ? 'a11y.unreadNotice' : 'a11y.readNotice';

    return Semantics(
      button: true,
      expanded: expanded,
      label: '${a11yKey.tr(args: [title])}, $meta',
      onTap: onTap,
      excludeSemantics: true,
      // At least 48dp tall, so the screen-reader tap target is big enough.
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: spacing.minTapTarget),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CategoryTile(letter: category.characters.first, filled: unread),
            SizedBox(width: spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: text.titleMedium?.copyWith(
                            fontWeight: unread ? FontWeight.w700 : null,
                          ),
                        ),
                      ),
                      if (unread) ...[
                        SizedBox(width: spacing.sm),
                        Pill(
                          background: colors.danger,
                          child: Text(
                            'card.new'.tr(),
                            style: text.labelSmall?.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ] else if (expanded) ...[
                        SizedBox(width: spacing.sm),
                        const _ReadMark(),
                      ],
                    ],
                  ),
                  SizedBox(height: spacing.xs),
                  Text(meta, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "✓ Read" shown on an open card once it is read.
class _ReadMark extends StatelessWidget {
  const _ReadMark();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: context.colors.primary);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check, size: style?.fontSize, color: style?.color),
        SizedBox(width: context.spacing.xs),
        Text('card.read'.tr(), style: style),
      ],
    );
  }
}

/// 40×40 rounded square with the category's first letter.
/// Filled with the accent colour when unread, tinted when read.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.letter, required this.filled});

  final String letter;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: context.spacing.iconTile,
      height: context.spacing.iconTile,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? colors.primary : colors.primaryTint,
        borderRadius: BorderRadius.circular(context.radii.tile),
      ),
      child: Text(
        letter,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: filled ? colors.onPrimary : colors.primary,
        ),
      ),
    );
  }
}
