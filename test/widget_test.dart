import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice101/app/theme/app_colors.dart';
import 'package:notice101/app/theme/app_spacing.dart';
import 'package:notice101/app/theme/app_theme.dart';
import 'package:notice101/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Widget app() => EasyLocalization(
    supportedLocales: supportedLocales,
    path: 'assets/translations',
    fallbackLocale: supportedLocales.first,
    child: const ProviderScope(child: Notice101App()),
  );

  testWidgets('shows the localized "Notices" title', (tester) async {
    await tester.runAsync(() => tester.pumpWidget(app()));
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
  });

  test('light and dark themes carry the design tokens', () {
    expect(AppTheme.light.extension<AppColors>(), AppColors.light);
    expect(AppTheme.dark.extension<AppColors>(), AppColors.dark);
    expect(AppTheme.light.extension<AppSpacing>()?.screen, 20);
    expect(AppTheme.light.extension<AppRadii>()?.card, 16);
  });
}
