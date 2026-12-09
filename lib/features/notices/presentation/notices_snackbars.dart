import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/app_failure.dart';

/// Shows a kind, localized message for a failure (never the raw error).
/// When [onRetry] is given the snackbar gets a "Retry" action.
void showFailureSnackBar(
  BuildContext context,
  AppFailure failure, {
  VoidCallback? onRetry,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(failure.messageKey.tr()),
        action: onRetry == null
            ? null
            : SnackBarAction(label: 'actions.retry'.tr(), onPressed: onRetry),
      ),
    );
}
