import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/test_app.dart';

/// Screen-reader labels, states and tap target sizes (CLAUDE.md §7).
void main() {
  setUpAll(initTestLocalization);

  late FakeNoticeRepository repo;

  setUp(() {
    repo = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b', isRead: true, hoursAgo: 30),
    ]);
  });

  testWidgets('cards say if they are unread and if they are open', (
    tester,
  ) async {
    await pumpNoticesApp(tester, repo);

    final unread = find.bySemanticsLabel(RegExp(r'^Unread notice: Title a'));
    final read = find.bySemanticsLabel(RegExp(r'^Notice: Title b'));
    expect(
      tester.getSemantics(unread),
      isSemantics(isButton: true, isExpanded: false),
    );
    expect(read, findsOneWidget);

    await tester.tap(unread);
    await tester.pumpAndSettle();

    // Opened and now read: the label changes and it reports "expanded".
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp(r'^Notice: Title a'))),
      isSemantics(isButton: true, isExpanded: true),
    );
  });

  testWidgets('filter chips report which one is selected', (tester) async {
    await pumpNoticesApp(tester, repo);

    expect(
      tester.getSemantics(find.text('All')),
      isSemantics(isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.textContaining('Unread  ')),
      isSemantics(isButton: true, isSelected: false),
    );
  });

  testWidgets('icon-only and code buttons have spoken labels', (tester) async {
    await pumpNoticesApp(tester, repo);

    expect(
      find.bySemanticsLabel('Switch language. Current: English'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Switch to dark mode'), findsOneWidget);
  });

  testWidgets('Mark unread is a button', (tester) async {
    await pumpNoticesApp(tester, repo);
    await tester.tap(find.text('Title b'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('Mark unread')),
      isSemantics(isButton: true),
    );
  });

  testWidgets('tap targets are at least 48dp', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpNoticesApp(tester, repo);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}
