import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/network/debug_flags.dart';

/// Bottom sheet with the "fail next load / save" switches (debug builds only).
Future<void> showDebugMenu(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => const _DebugMenu(),
  );
}

class _DebugMenu extends ConsumerStatefulWidget {
  const _DebugMenu();

  @override
  ConsumerState<_DebugMenu> createState() => _DebugMenuState();
}

class _DebugMenuState extends ConsumerState<_DebugMenu> {
  @override
  Widget build(BuildContext context) {
    final flags = ref.watch(debugFlagsProvider);
    final spacing = context.spacing;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.screen),
              child: Text(
                'debug.title'.tr(),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            SwitchListTile(
              title: Text('debug.failNextLoad'.tr()),
              value: flags.failNextLoad,
              onChanged: (on) => setState(() => flags.failNextLoad = on),
            ),
            SwitchListTile(
              title: Text('debug.failNextSave'.tr()),
              value: flags.failNextSave,
              onChanged: (on) => setState(() => flags.failNextSave = on),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.screen),
              child: Text(
                'debug.hint'.tr(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
