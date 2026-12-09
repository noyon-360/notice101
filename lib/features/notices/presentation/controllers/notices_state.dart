import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_category.dart';

part 'notices_state.freezed.dart';

/// Which notices the list shows: everything, only unread, or one category.
enum NoticeFilter {
  all,
  unread,
  exams(NoticeCategory.exams),
  classes(NoticeCategory.classes),
  general(NoticeCategory.general);

  const NoticeFilter([this.category]);

  /// Set for the category filters, null for All and Unread.
  final NoticeCategory? category;
}

/// Everything the notices screen needs to draw itself.
@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    /// Every loaded notice, newest first.
    required List<Notice> all,
    @Default(NoticeFilter.all) NoticeFilter filter,

    /// Notices whose read-state save is still in flight (double-tap guard).
    @Default(<String>{}) Set<String> pendingIds,

    /// True while "Mark all read" is being saved.
    @Default(false) bool markingAll,

    /// The card that is open (expanded in place), if any.
    String? expandedId,
  }) = _NoticesState;

  int get unreadCount => all.where((n) => !n.isRead).length;

  /// The notices to draw for the current filter. In "Unread", the open card
  /// stays visible after it is marked read, so it does not vanish under
  /// the user's finger.
  List<Notice> get visible => switch (filter) {
    NoticeFilter.all => all,
    NoticeFilter.unread =>
      all.where((n) => !n.isRead || n.id == expandedId).toList(),
    _ => all.where((n) => n.category == filter.category).toList(),
  };
}
