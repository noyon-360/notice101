import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/localized_digits.dart';
import '../../../../core/widgets/pill.dart';
import '../controllers/notices_state.dart';

/// "All" / "Unread 2" / category chips under the header (Figma: chips row).
/// One row that scrolls sideways, so it never overflows, even with large text.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final count = localizedNumber(unreadCount, context.locale.languageCode);
    String label(NoticeFilter filter) => switch (filter) {
      NoticeFilter.all => 'filters.all'.tr(),
      NoticeFilter.unread => '${'filters.unread'.tr()}  $count',
      _ => 'categories.${filter.category!.name}'.tr(),
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: spacing.screen),
      child: Row(
        children: [
          for (final filter in NoticeFilter.values) ...[
            if (filter != NoticeFilter.values.first)
              SizedBox(width: spacing.sm),
            _FilterChip(
              label: label(filter),
              selected: selected == filter,
              onTap: () => onSelected(filter),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: selected ? colors.onPrimary : colors.text,
      fontWeight: selected ? FontWeight.w600 : null,
    );

    return PillButton(
      onTap: onTap,
      selected: selected,
      background: selected ? colors.primary : colors.surface,
      borderColor: selected ? null : colors.border,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected) ...[
            Icon(Icons.check, size: style?.fontSize, color: style?.color),
            SizedBox(width: context.spacing.xs),
          ],
          Text(label, style: style),
        ],
      ),
    );
  }
}
