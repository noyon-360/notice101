import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice_repository.dart';

part 'notices_providers.g.dart';

/// The repository the UI talks to. It is declared here, in domain, so that
/// presentation never imports the data layer. `main.dart` overrides it with
/// the real implementation from data (dependency injection).
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError(
    'noticeRepositoryProvider must be overridden in main.dart',
  );
}
