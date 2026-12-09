import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/error/app_failure.dart';
import 'package:notice101/features/notices/domain/notice_category.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_card.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/test_app.dart';

/// Bonus (CLAUDE.md §3): category chips, swipe with Undo, attachment chip.
void main() {
  setUpAll(initTestLocalization);

  late FakeNoticeRepository repo;

  setUp(() {
    repo = FakeNoticeRepository([
      testNotice('a', link: 'https://example.com/a'),
      testNotice('b', category: NoticeCategory.classes, isRead: true),
    ]);
  });

  testWidgets('category chips filter the list', (tester) async {
    await pumpNoticesApp(tester, repo);
    expect(find.byType(NoticeCard), findsNWidgets(2));

    await tester.ensureVisible(find.text('Classes')); // the row scrolls
    await tester.tap(find.text('Classes'));
    await tester.pumpAndSettle();

    expect(find.text('Title b'), findsOneWidget);
    expect(find.text('Title a'), findsNothing);
  });

  testWidgets('an empty category says so', (tester) async {
    await pumpNoticesApp(tester, repo);
    await tester.ensureVisible(find.text('General'));
    await tester.tap(find.text('General'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('No General notices right now.'), findsOneWidget);
  });

  testWidgets('swipe marks read, UNDO brings it back', (tester) async {
    await pumpNoticesApp(tester, repo);
    expect(find.text('1 unread'), findsOneWidget);

    await tester.drag(find.text('Title a'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Marked as read'), findsOneWidget);
    expect(find.text('1 unread'), findsNothing);
    expect(find.text('Title a'), findsOneWidget); // card stays in the list

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.text('1 unread'), findsOneWidget);
    expect(repo.saveCalls, ['a:true', 'a:false']);
  });

  testWidgets('a failed swipe rolls back and offers RETRY', (tester) async {
    await pumpNoticesApp(tester, repo);
    repo.failNextSave = const ServerFailure();

    await tester.drag(find.text('Title a'), const Offset(500, 0));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('1 unread'), findsOneWidget);

    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();
    expect(find.text('1 unread'), findsNothing);
  });

  testWidgets('attachment chip copies the link', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    await pumpNoticesApp(tester, repo);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attachment'));
    await tester.pumpAndSettle();

    expect(copied, 'https://example.com/a');
    expect(find.text('Link copied'), findsOneWidget);
  });
}
