import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/pill.dart';
import 'debug_menu.dart';
import 'unread_badge.dart';

/// Title, unread badge, EN | BN toggle and subtitle.
/// In debug builds, long-press the title to open the debug menu.
class NoticesHeader extends StatelessWidget {
  const NoticesHeader({super.key, required this.unreadCount});

  /// Null while loading or on error: the badge is hidden then.
  final int? unreadCount;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.screen,
        spacing.sm,
        spacing.screen,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onLongPress: kDebugMode ? () => showDebugMenu(context) : null,
                child: Semantics(
                  header: true,
                  child: Text('notices.title'.tr(), style: text.headlineLarge),
                ),
              ),
              SizedBox(width: spacing.md),
              UnreadBadge(count: unreadCount ?? 0),
              const Spacer(),
              const _LanguageToggle(),
            ],
          ),
          SizedBox(height: spacing.xs),
          Text(
            'notices.subtitle'.tr(),
            style: text.bodyMedium?.copyWith(color: context.colors.muted),
          ),
        ],
      ),
    );
  }
}

/// "EN | BN" pill. The active language is highlighted; tap to switch.
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isBangla = context.locale.languageCode == 'bn';
    final base = Theme.of(context).textTheme.titleSmall;
    TextStyle? style(bool active) => base?.copyWith(
      color: active ? colors.primary : colors.muted,
      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
    );

    return Semantics(
      button: true,
      label: 'a11y.switchLanguage'.tr(),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(context.radii.pill),
        onTap: () => context.setLocale(Locale(isBangla ? 'en' : 'bn')),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.spacing.minTapTarget),
          child: Center(
            widthFactor: 1,
            child: Pill(
              background: colors.surface,
              borderColor: colors.border,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'language.en'.tr(), style: style(!isBangla)),
                    TextSpan(text: ' | ', style: style(false)),
                    TextSpan(text: 'language.bn'.tr(), style: style(isBangla)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
