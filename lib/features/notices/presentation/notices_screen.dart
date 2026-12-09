import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';

/// The single screen of the app. For now it only shows the localized title;
/// the list, filters and states arrive in the next phases.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.screen),
          child: Text(
            'notices.title'.tr(),
            style: textTheme.headlineMedium?.copyWith(
              color: context.colors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
