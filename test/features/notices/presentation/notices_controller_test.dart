import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/error/app_failure.dart';
import 'package:notice101/features/notices/domain/notices_providers.dart';
import 'package:notice101/features/notices/presentation/notices_controller.dart';
import 'package:notice101/features/notices/presentation/notices_state.dart';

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
