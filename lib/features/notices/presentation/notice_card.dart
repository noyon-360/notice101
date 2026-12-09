import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/pill.dart';
import '../domain/notice.dart';
import 'notice_time.dart';

/// One notice in the list. Unread is obvious without relying on colour:
/// bold title + "NEW" label + thick accent border + filled icon tile.
/// Read cards use a regular title, thin border and fade back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.notice});

  final Notice notice;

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
      container: true,
      label: '${a11yKey.tr(args: [title])}, $meta',
      excludeSemantics: true,
      child: Opacity(
        opacity: unread ? 1 : AppColors.readOpacity,
        child: Container(
          padding: EdgeInsets.all(spacing.cardPadding),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(context.radii.card),
            border: Border.all(
              color: unread ? colors.primary : colors.border,
              width: unread ? spacing.borderThick : spacing.borderThin,
            ),
          ),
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
      ),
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
