import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/error/app_failure.dart';
import 'package:notice101/features/notices/domain/notices_providers.dart';
import 'package:notice101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice101/features/notices/presentation/controllers/notices_state.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b'),
      testNotice('c', isRead: true),
    ]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  Future<NoticesState> load() =>
      container.read(noticesControllerProvider.future);

  test('loads notices and counts unread', () async {
    final state = await load();

    expect(state.all, hasLength(3));
    expect(state.unreadCount, 2);
  });

  test('unread filter shows only unread notices', () async {
    await load();
    controller().setFilter(NoticeFilter.unread);

    final state = container.read(noticesControllerProvider).value!;
    expect(state.visible.map((n) => n.id), ['a', 'b']);
  });

  test('a failed refresh keeps the list and returns the failure', () async {
    await load();
    repo.failNextFetch = const NetworkFailure();

    final failure = await controller().refresh();

    expect(failure, isA<NetworkFailure>());
    expect(container.read(noticesControllerProvider).value!.all, hasLength(3));
  });

  test('refresh keeps the selected filter', () async {
    await load();
    controller().setFilter(NoticeFilter.unread);

    await controller().refresh();

    final state = container.read(noticesControllerProvider).value!;
    expect(state.filter, NoticeFilter.unread);
  });

  NoticesState current() => container.read(noticesControllerProvider).value!;
  bool isRead(String id) => current().all.firstWhere((n) => n.id == id).isRead;

  group('open + mark read', () {
    test('opening marks read at once, before the save finishes', () async {
      await load();
      repo.saveGate = Completer<void>();

      final saving = controller().open('a');

      expect(current().expandedId, 'a');
      expect(isRead('a'), isTrue);
      expect(current().unreadCount, 1);
      expect(current().pendingIds, {'a'});

      repo.saveGate!.complete();
      expect(await saving, isNull);
      expect(current().pendingIds, isEmpty);
    });

    test('double tap while saving sends only one save', () async {
      await load();
      repo.saveGate = Completer<void>();

      final first = controller().open('a');
      await controller().open('a'); // collapses, no new save
      final third = controller().open('a'); // opens again, still pending

      repo.saveGate!.complete();
      await Future.wait([first, third]);
      expect(repo.saveCalls, ['a:true']);
    });

    test(
      'a failed save rolls back to unread and returns the failure',
      () async {
        await load();
        repo.failNextSave = const ServerFailure();

        final failure = await controller().open('a');

        expect(failure, isA<ServerFailure>());
        expect(isRead('a'), isFalse);
        expect(current().unreadCount, 2);
        expect(current().pendingIds, isEmpty);
      },
    );

    test('opening a read notice does not save anything', () async {
      await load();
      await controller().open('c');

      expect(current().expandedId, 'c');
      expect(repo.saveCalls, isEmpty);
    });

    test('mark unread flips it back and saves', () async {
      await load();
      await controller().markUnread('c');

      expect(isRead('c'), isFalse);
      expect(repo.saveCalls, ['c:false']);
    });

    test('in Unread, the open card stays visible after it is read', () async {
      await load();
      controller().setFilter(NoticeFilter.unread);
      await controller().open('a');

      expect(current().visible.map((n) => n.id), ['a', 'b']);

      await controller().open('a'); // collapse
      expect(current().visible.map((n) => n.id), ['b']);
    });

    test('refresh during a save keeps the optimistic value', () async {
      await load();
      repo.saveGate = Completer<void>();
      final saving = controller().open('a');

      await controller().refresh(); // fake server still says unread

      expect(isRead('a'), isTrue);
      repo.saveGate!.complete();
      await saving;
    });
  });

  group('rollback + mark all', () {
    test('a failed open closes the card (Figma: save failed)', () async {
      await load();
      repo.failNextSave = const ServerFailure();

      await controller().open('a');

      expect(current().expandedId, isNull);
      expect(isRead('a'), isFalse);
    });

    test('markRead (snackbar Retry) opens the card and saves', () async {
      await load();
      repo.failNextSave = const ServerFailure();
      await controller().open('a');

      final failure = await controller().markRead('a');

      expect(failure, isNull);
      expect(current().expandedId, 'a');
      expect(isRead('a'), isTrue);
    });

    test('mark all read is instant and saved once', () async {
      await load();
      repo.saveGate = Completer<void>();

      final saving = controller().markAllRead();
      expect(current().unreadCount, 0);
      expect(current().markingAll, isTrue);

      await controller().markAllRead(); // double tap: ignored
      repo.saveGate!.complete();
      expect(await saving, isNull);

      expect(repo.saveCalls, ['all']);
      expect(current().markingAll, isFalse);
    });

    test('a failed mark all restores exactly the previous flags', () async {
      await load();
      repo.failNextSave = const NetworkFailure();

      final failure = await controller().markAllRead();

      expect(failure, isA<NetworkFailure>());
      expect(isRead('a'), isFalse);
      expect(isRead('b'), isFalse);
      expect(isRead('c'), isTrue);
      expect(current().unreadCount, 2);
    });

    test('single saves are ignored while mark all is saving', () async {
      await load();
      repo.saveGate = Completer<void>();
      final saving = controller().markAllRead();

      await controller().markUnread('c');

      repo.saveGate!.complete();
      await saving;
      expect(repo.saveCalls, ['all']);
    });
  });

  test('a failed first load is an error, retry loads again', () async {
    repo.failNextFetch = const ServerFailure();
    container.listen(noticesControllerProvider, (_, _) {});

    await expectLater(load(), throwsA(isA<ServerFailure>()));
    expect(container.read(noticesControllerProvider).hasError, isTrue);

    controller().retry();
    final state = await load();
    expect(state.all, hasLength(3));
  });
}
