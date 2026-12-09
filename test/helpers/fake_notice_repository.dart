import 'dart:async';

import 'package:notice101/core/error/app_failure.dart';
import 'package:notice101/features/notices/domain/notice.dart';
import 'package:notice101/features/notices/domain/notice_category.dart';
import 'package:notice101/features/notices/domain/notice_repository.dart';

/// In-memory repository for controller and widget tests.
/// - [fetchGate]: when set, fetches wait until it completes (to see loading).
/// - [failNextFetch] / [failNextSave]: the next call throws, then resets.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(List<Notice> notices) : notices = [...notices];

  List<Notice> notices;
  Completer<void>? fetchGate;
  Completer<void>? saveGate;
  AppFailure? failNextFetch;
  AppFailure? failNextSave;
  int fetchCount = 0;
  final List<String> saveCalls = [];

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    fetchCount++;
    await fetchGate?.future;
    final failure = failNextFetch;
    failNextFetch = null;
    if (failure != null) throw failure;
    return [
      for (final n in notices)
        if (!unreadOnly || !n.isRead) n,
    ];
  }

  @override
  Future<void> setRead(String id, {required bool isRead}) async {
    saveCalls.add('$id:$isRead');
    await _save();
    notices = [
      for (final n in notices) n.id == id ? n.copyWith(isRead: isRead) : n,
    ];
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) async {
    saveCalls.add('all');
    await _save();
    notices = [for (final n in notices) n.copyWith(isRead: true)];
  }

  Future<void> _save() async {
    await saveGate?.future;
    final failure = failNextSave;
    failNextSave = null;
    if (failure != null) throw failure;
  }
}

/// A notice published [hoursAgo] hours before now.
Notice testNotice(
  String id, {
  bool isRead = false,
  int hoursAgo = 2,
  NoticeCategory category = NoticeCategory.exams,
  String? link,
}) {
  return Notice(
    id: id,
    category: category,
    titleEn: 'Title $id',
    titleBn: 'শিরোনাম $id',
    bodyEn: 'Body $id',
    bodyBn: 'বিবরণ $id',
    publishedAt: DateTime.now().subtract(Duration(hours: hoursAgo)),
    isRead: isRead,
    link: link,
  );
}
