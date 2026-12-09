import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/app_failure.dart';

/// Snackbar with a kind message and a RETRY button
/// (Figma: 3 · Save failed). Never shows the raw error.
void showRetrySnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onRetry,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'snack.retry'.tr(), onPressed: onRetry),
      ),
    );
}

/// Snackbar confirming a change, with UNDO (used after a swipe).
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'snack.undo'.tr(), onPressed: onUndo),
      ),
    );
}

/// Runs [action]. If it fails, shows a snackbar whose RETRY runs the same
/// action again (and again, until it works or the user ignores it).
///
/// [failedMessageKey] says what went wrong, e.g. "Couldn't mark as read".
/// Without it, the failure's own message is used ("Check your connection…").
Future<void> runWithRetry(
  BuildContext context, {
  required Future<AppFailure?> Function() action,
  String? failedMessageKey,
}) async {
  final failure = await action();
  if (failure == null || !context.mounted) return;

  showRetrySnackBar(
    context,
    message: (failedMessageKey ?? failure.messageKey).tr(),
    onRetry: () => runWithRetry(
      context,
      action: action,
      failedMessageKey: failedMessageKey,
    ),
  );
}
