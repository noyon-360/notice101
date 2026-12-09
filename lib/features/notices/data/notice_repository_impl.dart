import '../../../core/storage/local_store.dart';
import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'notices_remote_source.dart';

/// Combines the server (remote) with what this phone remembers (local).
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._remote, this._local);

  final NoticesRemoteSource _remote;
  final LocalStore _local;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    final response = await _remote.getNotices(unreadOnly: unreadOnly);
    final localFlags = _local.readFlags();

    // A flag saved on this phone wins over the server's value. This is what
    // keeps read state after a restart (the mock server forgets on restart).
    final notices = [
      for (final dto in response.notices)
        dto.toEntity().copyWith(isRead: localFlags[dto.id] ?? dto.isRead),
    ];

    notices.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return unreadOnly ? notices.where((n) => !n.isRead).toList() : notices;
  }

  @override
  Future<void> setRead(String id, {required bool isRead}) async {
    // Save locally only after the server accepted it, so a failed save
    // never leaves a wrong flag behind.
    await _remote.setRead(id, isRead: isRead);
    await _local.saveReadFlags([id], isRead: isRead);
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) async {
    await _remote.markAllRead();
    await _local.saveReadFlags(ids, isRead: true);
  }
}
