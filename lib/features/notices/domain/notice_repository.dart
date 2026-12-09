import 'notice.dart';

/// What the app needs from "the place notices come from".
/// Presentation only knows this interface; the data layer implements it.
///
/// Every method throws an `AppFailure` (see core/error) when it fails,
/// never a raw Dio or platform exception.
abstract interface class NoticeRepository {
  /// All notices, newest first, with locally saved read flags merged in.
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  /// Saves the read state of one notice (used for "open" and "Mark unread").
  Future<void> setRead(String id, {required bool isRead});

  /// Marks every notice read. [ids] are remembered locally so the
  /// state survives an app restart.
  Future<void> markAllRead(Iterable<String> ids);
}
