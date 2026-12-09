import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice101/app/theme/app_colors.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/app/theme/app_theme.dart';
import 'package:notice101/core/error/app_failure.dart';
import 'package:notice101/core/l10n/localized_digits.dart';
import 'package:notice101/core/widgets/skeleton.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_time.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/test_app.dart';

void main() {
  setUpAll(initTestLocalization);

  late FakeNoticeRepository repo;

  setUp(() {
    repo = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b', isRead: true, hoursAgo: 30),
    ]);
  });

  testWidgets('shows the skeleton while loading, then the cards', (
    tester,
  ) async {
    repo.fetchGate = Completer<void>();
    await pumpNoticesApp(tester, repo);

    expect(find.text('Notices'), findsOneWidget);
    expect(find.byType(SkeletonList), findsOneWidget);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(SkeletonList), findsNothing);
    expect(find.byType(NoticeCard), findsNWidgets(2));
    expect(find.text('1 unread'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Unread notice: Title a')), findsOne);
  });

  testWidgets('tapping a card opens it in place and marks it read', (
    tester,
  ) async {
    await pumpNoticesApp(tester, repo);
    expect(find.text('Body a'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text('Body a'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Mark unread'), findsOneWidget);
    expect(find.text('NEW'), findsNothing);
    expect(find.text('1 unread'), findsNothing); // badge hidden at 0

    await tester.tap(find.text('Mark unread'));
    await tester.pumpAndSettle();
    expect(find.text('1 unread'), findsOneWidget);
  });

  testWidgets('failed save: back to unread, snackbar, RETRY works', (
    tester,
  ) async {
    await pumpNoticesApp(tester, repo);
    repo.failNextSave = const ServerFailure();

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget); // rolled back
    expect(find.text('1 unread'), findsOneWidget);
    expect(find.text('Body a'), findsNothing); // card closed

    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();

    expect(find.text('NEW'), findsNothing);
    expect(find.text('Body a'), findsOneWidget);
    expect(repo.saveCalls, ['a:true', 'a:true']);
  });

  testWidgets('Mark all read clears the badge and hides itself', (
    tester,
  ) async {
    repo.notices = [testNotice('a'), testNotice('b')];
    await pumpNoticesApp(tester, repo);
    expect(find.text('2 unread'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('2 unread'), findsNothing);
    expect(find.text('NEW'), findsNothing);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('Unread filter with nothing unread shows "all caught up"', (
    tester,
  ) async {
    repo.notices = [testNotice('b', isRead: true)];
    await pumpNoticesApp(tester, repo);

    await tester.tap(find.textContaining('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('a failed load shows the error view and Retry works', (
    tester,
  ) async {
    repo.failNextFetch = const NetworkFailure();
    await pumpNoticesApp(tester, repo);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(NoticeCard), findsNWidgets(2));
  });

  testWidgets('Bangla shows translated text and Bangla digits', (tester) async {
    await pumpNoticesApp(tester, repo, locale: const Locale('bn'));

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('১টি অপঠিত'), findsOneWidget);
    expect(find.text('শিরোনাম a'), findsOneWidget);
  });

  testWidgets('time labels are short and friendly', (tester) async {
    await pumpNoticesApp(tester, repo);
    final now = DateTime(2026, 12, 9, 12);
    String label(DateTime t) =>
        noticeTimeLabel(t, now: now, languageCode: 'en');

    expect(label(now.subtract(const Duration(hours: 2))), '2 h ago');
    expect(label(DateTime(2026, 12, 8, 9)), 'Yesterday');
    expect(label(DateTime(2026, 12, 7, 9)), 'Mon');
    expect(label(DateTime(2026, 11, 20, 9)), 'Nov 20');
  });

  for (final locale in const [Locale('en'), Locale('bn')]) {
    testWidgets('2x text fits on a phone (${locale.languageCode})', (
      tester,
    ) async {
      await pumpNoticesApp(tester, repo, locale: locale, textScale: 2);
      await tester.tap(find.byType(NoticeCard).first);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull); // no overflow errors
    });
  }

  testWidgets('the sun/moon button switches theme and remembers it', (
    tester,
  ) async {
    await pumpNoticesApp(tester, repo); // tests start in light mode
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(NoticeCard).first)).brightness;
    expect(brightness(), Brightness.light);

    await tester.tap(find.bySemanticsLabel('Switch to dark mode'));
    await tester.pumpAndSettle();

    expect(brightness(), Brightness.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');
  });

  test('numbers use Bangla digits in Bangla', () {
    expect(localizedNumber(12, 'bn'), '১২');
    expect(localizedNumber(12, 'en'), '12');
  });

  test('light and dark themes carry the design tokens', () {
    expect(AppTheme.light.extension<AppColors>(), AppColors.light);
    expect(AppTheme.dark.extension<AppColors>(), AppColors.dark);
    expect(AppTheme.light.extension<AppSpacing>()?.screen, 20);
    expect(AppTheme.light.extension<AppRadii>()?.card, 16);
  });
}
