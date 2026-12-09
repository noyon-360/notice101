import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small wrapper around shared_preferences that remembers read state on the
/// phone, so it survives an app restart.
///
/// Stored as a map `{noticeId: isRead}` (not only a set of read ids) so that
/// "Mark unread" on a notice the server says is read is also remembered.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _readFlagsKey = 'notice_read_flags';

  /// The read flags the user changed on this phone.
  Map<String, bool> readFlags() {
    final raw = _prefs.getString(_readFlagsKey);
    if (raw == null) return {};
    return Map<String, bool>.from(jsonDecode(raw) as Map);
  }

  Future<void> saveReadFlags(Iterable<String> ids, {required bool isRead}) {
    final flags = readFlags();
    for (final id in ids) {
      flags[id] = isRead;
    }
    return _prefs.setString(_readFlagsKey, jsonEncode(flags));
  }
}
