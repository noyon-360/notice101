import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/state_views.dart';
import 'filter_chips.dart';
import 'notice_card.dart';
import 'notices_controller.dart';
import 'notices_header.dart';
import 'notices_snackbars.dart';
import 'notices_state.dart';

/// The single screen of the app: header, filter chips and the list,
/// which shows a skeleton, an error, an empty message or the notices.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final data = notices.value;

    final Widget body;
    if (data != null) {
      body = _NoticeList(state: data);
    } else if (notices.isLoading) {
      body = const SkeletonList();
    } else {
      final error = notices.error;
      body = Center(
        child: SingleChildScrollView(
          child: StateView(
            icon: Icons.priority_high_rounded,
            iconColor: context.colors.danger,
            title: 'error.loadTitle'.tr(),
            message: (error is AppFailure ? error.messageKey : 'errors.unknown')
                .tr(),
            actionLabel: 'actions.retry'.tr(),
            onAction: controller.retry,
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NoticesHeader(
              unreadCount: data?.unreadCount,
              onMarkAllRead:
                  data == null || data.unreadCount == 0 || data.markingAll
                  ? null
                  : () => runWithRetry(
                      context,
                      action: controller.markAllRead,
                      failedMessageKey: 'snack.markAllFailed',
                    ),
            ),
            FilterChips(
              selected: data?.filter ?? NoticeFilter.all,
              unreadCount: data?.unreadCount ?? 0,
              onSelected: controller.setFilter,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// The loaded list with pull-to-refresh, or the empty message.
class _NoticeList extends ConsumerWidget {
  const _NoticeList({required this.state});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final visible = state.visible;
    final controller = ref.read(noticesControllerProvider.notifier);

    return RefreshIndicator(
      color: context.colors.primary,
      backgroundColor: context.colors.surface,
      onRefresh: () => runWithRetry(context, action: controller.refresh),
      child: visible.isEmpty
          ? _EmptyView(filter: state.filter)
          : ListView.separated(
              // Always scrollable, so pull-to-refresh works with few items.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                spacing.screen,
                spacing.xs,
                spacing.screen,
                spacing.screen,
              ),
              itemCount: visible.length,
              separatorBuilder: (_, _) => SizedBox(height: spacing.listGap),
              itemBuilder: (_, i) {
                final notice = visible[i];
                return NoticeCard(
                  key: ValueKey(notice.id),
                  notice: notice,
                  expanded: notice.id == state.expandedId,
                  onTap: () => _open(context, controller, notice.id),
                  onMarkUnread: () => runWithRetry(
                    context,
                    action: () => controller.markUnread(notice.id),
                    failedMessageKey: 'snack.markUnreadFailed',
                  ),
                );
              },
            ),
    );
  }

  /// Opens a card. If marking it read fails, the snackbar's Retry opens it
  /// again and marks it read (not a toggle, so it never closes by mistake).
  Future<void> _open(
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
}

/// Empty message that can still be pulled to refresh.
class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.filter});

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    final unread = filter == NoticeFilter.unread;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: StateView(
              icon: unread ? Icons.check_rounded : Icons.inbox_outlined,
              iconColor: context.colors.primary,
              title: (unread ? 'empty.unreadTitle' : 'empty.allTitle').tr(),
              message: (unread ? 'empty.unreadBody' : 'empty.allBody').tr(),
            ),
          ),
        ),
      ),
    );
  }
}
