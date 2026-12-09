import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/router.dart';
import 'app/theme/app_theme.dart';
import 'core/network/debug_flags.dart';
import 'features/notices/data/notices_data_providers.dart';
import 'features/notices/domain/notices_providers.dart';

const supportedLocales = [Locale('en'), Locale('bn')];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: supportedLocales,
      path: 'assets/translations',
      fallbackLocale: supportedLocales.first,
      child: ProviderScope(
        // The only place that knows about the data layer: plug the real
        // repository into the provider that presentation depends on.
        overrides: [
          noticeRepositoryProvider.overrideWith(
            (ref) => createNoticeRepository(
              prefs: prefs,
              flags: ref.watch(debugFlagsProvider),
            ),
          ),
        ],
        child: const Notice101App(),
      ),
    ),
  );
}

/// Root widget: wires localization, light/dark theme and the router.
class Notice101App extends StatelessWidget {
  const Notice101App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (_) => 'app.name'.tr(),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
