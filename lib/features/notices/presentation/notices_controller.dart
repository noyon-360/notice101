import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_failure.dart';
import '../domain/notice_repository.dart';
import '../domain/notices_providers.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

/// Holds the notices screen state and every action the user can take.
/// Depends only on the abstract [NoticeRepository] from domain.
///
/// While loading the first time the value is `AsyncLoading` (skeleton);
/// if that fails it is `AsyncError` (error view with Retry).
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesState> build() async {
    final notices = await _repository.fetchNotices();
    return NoticesState(all: notices);
  }

  void setFilter(NoticeFilter filter) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(filter: filter));
  }

  /// Retry from the error view: start over and show the skeleton again.
  void retry() => ref.invalidateSelf();

  /// Pull-to-refresh: the list stays on screen while we fetch.
  /// Returns the failure (for a snackbar) or null when it worked.
  Future<AppFailure?> refresh() async {
    if (state.value == null) {
      retry();
      return null;
    }
    try {
      final notices = await _repository.fetchNotices();
      // Read the latest state again: the user may have changed the filter.
      final latest = state.value;
      if (latest != null) state = AsyncData(latest.copyWith(all: notices));
      return null;
    } on AppFailure catch (failure) {
      return failure;
    }
  }
}
