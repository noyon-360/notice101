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
            NoticesHeader(unreadCount: data?.unreadCount),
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

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final failure = await ref
        .read(noticesControllerProvider.notifier)
        .refresh();
    if (failure != null && context.mounted) {
      showFailureSnackBar(context, failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final visible = state.visible;
    final controller = ref.read(noticesControllerProvider.notifier);

    return RefreshIndicator(
      color: context.colors.primary,
      backgroundColor: context.colors.surface,
      onRefresh: () => _refresh(context, ref),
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
                  onTap: () => _run(context, controller.open(notice.id)),
                  onMarkUnread: () =>
                      _run(context, controller.markUnread(notice.id)),
                );
              },
            ),
    );
  }

  /// Waits for an action and shows a snackbar if its save failed.
  Future<void> _run(BuildContext context, Future<AppFailure?> action) async {
    final failure = await action;
    if (failure != null && context.mounted) {
      showFailureSnackBar(context, failure);
    }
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
