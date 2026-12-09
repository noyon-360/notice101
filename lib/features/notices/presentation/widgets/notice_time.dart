import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/localized_digits.dart';

/// Short, friendly time for a card: "Just now", "5 min ago", "2 h ago",
/// "Yesterday", a weekday ("Mon") within a week, else a date ("Nov 20").
/// [now] is a parameter so tests can pin the clock.
String noticeTimeLabel(
  DateTime publishedAt, {
  required DateTime now,
  required String languageCode,
}) {
  final published = publishedAt.toLocal();
  final age = now.difference(published);
  String number(int value) => localizedNumber(value, languageCode);

  if (age.inMinutes < 1) return 'time.justNow'.tr();
  if (age.inHours < 1) {
    return 'time.minutesAgo'.tr(args: [number(age.inMinutes)]);
  }
  if (age.inHours < 24) return 'time.hoursAgo'.tr(args: [number(age.inHours)]);

  final days = DateUtils.dateOnly(now)
      .difference(DateUtils.dateOnly(published))
      .inDays;
  if (days == 1) return 'time.yesterday'.tr();
  if (days < 7) return 'time.weekdays'.tr().split(',')[published.weekday - 1];

  final month = 'time.months'.tr().split(',')[published.month - 1];
  return 'time.date'.tr(
    namedArgs: {'month': month, 'day': number(published.day)},
  );
}
