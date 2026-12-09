import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/error/app_failure.dart';
import 'package:notice101/core/network/debug_flags.dart';
import 'package:notice101/core/network/dio_client.dart';
import 'package:notice101/core/network/mock_adapter.dart';
import 'package:notice101/core/storage/local_store.dart';
import 'package:notice101/features/notices/data/notice_repository_impl.dart';
import 'package:notice101/features/notices/data/notices_remote_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DebugFlags flags;
  late bool online;

  /// Real repository + real mock API, but no delay and no asset bundle.
  Future<NoticeRepositoryImpl> createRepo({
    Map<String, bool> savedFlags = const {},
  }) async {
    SharedPreferences.setMockInitialValues({
      if (savedFlags.isNotEmpty) 'notice_read_flags': jsonEncode(savedFlags),
    });
    final adapter = MockNoticesAdapter(
      flags: flags,
      latency: Duration.zero,
      loadJson: () => File('assets/mock/notices.json').readAsString(),
      isOnline: () async => online,
    );
    final remote = NoticesRemoteSource(createDioClient(adapter));
    final local = LocalStore(await SharedPreferences.getInstance());
    return NoticeRepositoryImpl(remote, local);
  }

  setUp(() {
    flags = DebugFlags();
    online = true;
  });

  test('loads 12 notices, newest first, 5 unread', () async {
    final notices = await (await createRepo()).fetchNotices();

    expect(notices, hasLength(12));
    expect(notices.first.id, 'n01');
    expect(notices.where((n) => !n.isRead), hasLength(5));
  });

  test('locally saved read flags win over the server value', () async {
    // n01 is unread on the server, n03 is read on the server.
    final repo = await createRepo(savedFlags: {'n01': true, 'n03': false});
    final notices = await repo.fetchNotices();

    expect(notices.firstWhere((n) => n.id == 'n01').isRead, isTrue);
    expect(notices.firstWhere((n) => n.id == 'n03').isRead, isFalse);
  });

  test('unread filter returns only unread notices', () async {
    final notices = await (await createRepo()).fetchNotices(unreadOnly: true);

    expect(notices, hasLength(5));
    expect(notices.every((n) => !n.isRead), isTrue);
  });

  test('setRead updates the server and survives a restart', () async {
    final repo = await createRepo();
    await repo.setRead('n02', isRead: true);

    final again = await repo.fetchNotices();
    expect(again.firstWhere((n) => n.id == 'n02').isRead, isTrue);

    // A new mock server (app restart) forgets, the phone remembers.
    final prefs = await SharedPreferences.getInstance();
    expect(LocalStore(prefs).readFlags(), {'n02': true});
  });

  test('a failed save throws ServerFailure and saves nothing', () async {
    final repo = await createRepo();
    flags.failNextSave = true;

    await expectLater(
      repo.setRead('n02', isRead: true),
      throwsA(isA<ServerFailure>()),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(LocalStore(prefs).readFlags(), isEmpty);

    // The switch fails only once.
    await repo.setRead('n02', isRead: true);
    expect(LocalStore(prefs).readFlags(), {'n02': true});
  });

  test('"fail next load" fails once, then loads again', () async {
    final repo = await createRepo();
    flags.failNextLoad = true;

    await expectLater(repo.fetchNotices(), throwsA(isA<ServerFailure>()));
    expect(await repo.fetchNotices(), hasLength(12));
  });

  test('offline gives a NetworkFailure', () async {
    final repo = await createRepo();
    online = false;

    await expectLater(repo.fetchNotices(), throwsA(isA<NetworkFailure>()));
  });

  test('markAllRead leaves no unread notice', () async {
    final repo = await createRepo();
    final ids = (await repo.fetchNotices()).map((n) => n.id);

    await repo.markAllRead(ids);

    expect(await repo.fetchNotices(unreadOnly: true), isEmpty);
  });
}
