import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/debug_flags.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_adapter.dart';
import '../../../core/storage/local_store.dart';
import '../domain/notice_repository.dart';
import 'notice_repository_impl.dart';
import 'notices_remote_source.dart';

/// Builds the real repository: Dio + mock API + local storage.
/// Called once from `main.dart` to override `noticeRepositoryProvider`.
NoticeRepository createNoticeRepository({
  required SharedPreferences prefs,
  required DebugFlags flags,
}) {
  final dio = createDioClient(MockNoticesAdapter(flags: flags));
  return NoticeRepositoryImpl(NoticesRemoteSource(dio), LocalStore(prefs));
}
