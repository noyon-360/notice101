import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/notice.dart';
import '../controllers/notices_controller.dart';
import 'notices_snackbars.dart';

// The user flows that combine a controller action with a snackbar.
// Kept out of the widgets so each flow reads top to bottom.

/// Opens a card. If marking it read fails, the snackbar's Retry opens it
/// again and marks it read (not a toggle, so it never closes by mistake).
Future<void> openNotice(
  BuildContext context,
  NoticesController controller,
  String id,
) async {
  final failure = await controller.open(id);
  if (failure == null || !context.mounted) return;
  showRetrySnackBar(
    context,
    message: 'snack.markReadFailed'.tr(),
    onRetry: () => runWithRetry(
      context,
      action: () => controller.markRead(id),
      failedMessageKey: 'snack.markReadFailed',
    ),
  );
}

/// Swipe flips read/unread. Success → "Marked as read" + UNDO;
/// failure → rollback + RETRY. Ignored while that notice is still saving.
Future<void> swipeNotice(
  BuildContext context,
  NoticesController controller,
  Notice notice,
) async {
  if (controller.isBusy(notice.id)) return;
  final isRead = !notice.isRead;
  String failedKey(bool read) =>
      read ? 'snack.markReadFailed' : 'snack.markUnreadFailed';

  final failure = await controller.setReadState(notice.id, isRead: isRead);
  if (!context.mounted) return;
  if (failure != null) {
    showRetrySnackBar(
      context,
      message: failedKey(isRead).tr(),
      onRetry: () => swipeNotice(context, controller, notice),
    );
    return;
  }
  showUndoSnackBar(
    context,
    message: (isRead ? 'snack.markedRead' : 'snack.markedUnread').tr(),
    onUndo: () => runWithRetry(
      context,
      action: () => controller.setReadState(notice.id, isRead: !isRead),
      failedMessageKey: failedKey(!isRead),
    ),
  );
}
