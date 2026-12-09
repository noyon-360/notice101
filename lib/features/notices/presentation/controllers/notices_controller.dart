import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/notice.dart';
import '../../domain/notice_repository.dart';
import '../../domain/notices_providers.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

/// Holds the notices screen state and every action the user can take.
/// Depends only on the abstract [NoticeRepository] from domain.
///
/// While loading the first time the value is `AsyncLoading` (skeleton);
/// if that fails it is `AsyncError` (error view with Retry).
/// Actions that can fail return the [AppFailure] (or null on success) so the
/// screen can show a snackbar.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesState> build() async {
    final notices = await _repository.fetchNotices();
    return NoticesState(all: notices);
  }

  /// Switching filter also closes the open card.
  void setFilter(NoticeFilter filter) =>
      _update((s) => s.copyWith(filter: filter, expandedId: null));

  /// Retry from the error view: start over and show the skeleton again.
  void retry() => ref.invalidateSelf();

  /// Pull-to-refresh: the list stays on screen while we fetch.
  Future<AppFailure?> refresh() async {
    if (state.value == null) {
      retry();
      return null;
    }
    try {
      final fresh = await _repository.fetchNotices();
      _update((s) {
        // A save still in flight wins over the (older) server value.
        final mine = {for (final n in s.all) n.id: n};
        return s.copyWith(
          all: [
            for (final n in fresh)
              s.pendingIds.contains(n.id) ? mine[n.id] ?? n : n,
          ],
        );
      });
      return null;
    } on AppFailure catch (failure) {
      return failure;
    }
  }

  /// Tap on a card: expand it in place, or collapse it if already open.
  /// Opening an unread notice marks it read right away (optimistic).
  Future<AppFailure?> open(String id) async {
    final current = state.value;
    if (current == null) return null;

    final opening = current.expandedId != id;
    _update((s) => s.copyWith(expandedId: opening ? id : null));
    if (!opening) return null;
    return _saveReadState(id, isRead: true);
  }

  /// Retry after a failed open: open the card (never toggle) and mark read.
  Future<AppFailure?> markRead(String id) {
    _update((s) => s.copyWith(expandedId: id));
    return _saveReadState(id, isRead: true);
  }

  Future<AppFailure?> markUnread(String id) =>
      _saveReadState(id, isRead: false);

  /// True while [id] (or "Mark all read") is saving: extra swipes are ignored.
  bool isBusy(String id) {
    final current = state.value;
    return current == null ||
        current.markingAll ||
        current.pendingIds.contains(id);
  }

  /// Swipe, Undo and their Retry: set (never toggle) the read state.
  Future<AppFailure?> setReadState(String id, {required bool isRead}) =>
      _saveReadState(id, isRead: isRead);

  /// Marks every notice read at once; on failure restores the snapshot.
  /// A second tap while saving is ignored.
  Future<AppFailure?> markAllRead() async {
    final current = state.value;
    if (current == null || current.markingAll || current.unreadCount == 0) {
      return null;
    }
    final before = {for (final n in current.all) n.id: n.isRead};

    _update(
      (s) => s.copyWith(
        all: [for (final n in s.all) n.copyWith(isRead: true)],
        markingAll: true,
      ),
    );

    try {
      await _repository.markAllRead(before.keys);
      _update((s) => s.copyWith(markingAll: false));
      return null;
    } on AppFailure catch (failure) {
      _update(
        (s) => s.copyWith(
          all: [
            for (final n in s.all) n.copyWith(isRead: before[n.id] ?? n.isRead),
          ],
          markingAll: false,
        ),
      );
      return failure;
    }
  }

  /// Optimistic update with rollback:
  /// 1. change the notice on screen at once (badge counts down instantly),
  /// 2. save through the repository,
  /// 3. if the save fails, put the old value back and return the failure.
  ///    A failed "mark read" also closes the card (Figma: 3 · Save failed).
  /// While a save for [id] or "Mark all read" is in flight, taps are ignored.
  Future<AppFailure?> _saveReadState(String id, {required bool isRead}) async {
    final current = state.value;
    final notice = current?.all.where((n) => n.id == id).firstOrNull;
    if (current == null || notice == null || current.markingAll) return null;
    if (notice.isRead == isRead || current.pendingIds.contains(id)) return null;

    _update(
      (s) => s.copyWith(
        all: _withReadState(s.all, id, isRead),
        pendingIds: {...s.pendingIds, id},
      ),
    );

    try {
      await _repository.setRead(id, isRead: isRead);
      _update((s) => s.copyWith(pendingIds: {...s.pendingIds}..remove(id)));
      return null;
    } on AppFailure catch (failure) {
      _update(
        (s) => s.copyWith(
          all: _withReadState(s.all, id, !isRead),
          pendingIds: {...s.pendingIds}..remove(id),
          expandedId: isRead && s.expandedId == id ? null : s.expandedId,
        ),
      );
      return failure;
    }
  }

  List<Notice> _withReadState(List<Notice> notices, String id, bool isRead) => [
    for (final n in notices) n.id == id ? n.copyWith(isRead: isRead) : n,
  ];

  /// Changes the loaded state (does nothing while loading or on error).
  void _update(NoticesState Function(NoticesState current) change) {
    final current = state.value;
    if (current != null) state = AsyncData(change(current));
  }
}
