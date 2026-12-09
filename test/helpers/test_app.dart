import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice101/features/notices/domain/notice_repository.dart';
import 'package:notice101/features/notices/domain/notices_providers.dart';
import 'package:notice101/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Call once per test file (in setUpAll).
Future<void> initTestLocalization() async {
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
}

/// Pumps the real app with [repository] instead of the mock API.
Future<void> pumpNoticesApp(
  WidgetTester tester,
  NoticeRepository repository, {
  Locale locale = const Locale('en'),
}) async {
  await tester.runAsync(
    () => tester.pumpWidget(
      EasyLocalization(
        supportedLocales: supportedLocales,
        path: 'assets/translations',
        fallbackLocale: supportedLocales.first,
        startLocale: locale,
        saveLocale: false,
        child: ProviderScope(
          retry: (_, _) => null,
          overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
          child: const Notice101App(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
