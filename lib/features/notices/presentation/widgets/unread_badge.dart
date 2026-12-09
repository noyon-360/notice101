import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/localized_digits.dart';
import '../../../../core/widgets/pill.dart';

/// "2 unread" pill next to the title. Hidden when nothing is unread.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    final label = 'notices.unreadBadge'.tr(
      args: [localizedNumber(count, context.locale.languageCode)],
    );
    return Semantics(
      liveRegion: true, // screen readers announce the new count
      child: Pill(
        background: context.colors.primary,
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: context.colors.onPrimary),
        ),
      ),
    );
  }
}
