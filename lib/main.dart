import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/router.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/theme_mode_controller.dart';
import 'core/network/debug_flags.dart';
import 'core/storage/preferences_provider.dart';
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
        // No automatic retries: a failed load shows the error view and the
        // user decides when to retry.
        retry: (_, _) => null,
        // The only place that knows about the data layer: plug the real
        // repository into the provider that presentation depends on.
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          noticeRepositoryProvider.overrideWith(
            (ref) => createNoticeRepository(
              prefs: ref.watch(sharedPreferencesProvider),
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
class Notice101App extends ConsumerWidget {
  const Notice101App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (_) => 'app.name'.tr(),
      debugShowCheckedModeBanner: false,
      // easy_localization's delegates (our JSON strings) + material_ui's own
      // Material/Cupertino strings: without the second list, Material widgets
      // such as RefreshIndicator crash in Bangla.
      localizationsDelegates: [
        ...context.localizationDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeControllerProvider),
      routerConfig: appRouter,
    );
  }
}
