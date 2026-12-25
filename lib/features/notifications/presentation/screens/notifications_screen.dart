import '../../../../core/l10n/time_ago.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/app_notification.dart';
import '../notification_destination.dart';
import '../bloc/notifications_bloc.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/analytics/activity_tracker.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotificationsBloc>()..add(LoadNotificationsEvent()),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
        context.read<NotificationsBloc>().add(LoadMoreNotificationsEvent());
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(BuildContext context, AppNotification n) {
    ActivityTracker.instance.track('notification_opened', props: {'kind': n.kind ?? '', 'from': 'list'});
    if (!n.read) context.read<NotificationsBloc>().add(MarkNotificationReadEvent(n.id));

    final path = NotificationDestination.resolve(n);
    if (path != null) {
      // Tab roots switch tabs; everything else opens on top, so Back returns to the list.
      NotificationDestination.isTab(path) ? context.go(path) : context.push(path);
    } else {
      // Nothing to open in the app: show the whole message instead of doing nothing.
      _showDetails(context, n);
    }
  }

  void _showDetails(BuildContext context, AppNotification n) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n.title, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                localizedAgo(ctx.l10n, n.createdAt),
                style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              SelectableText(
                n.message.isEmpty ? context.l10n.noFurtherDetails : n.message,
                style: const TextStyle(fontSize: 15, height: 1.45),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.close)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notifications),
        actions: [
          BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) {
              final hasUnread = state is NotificationsLoaded && state.unreadCount > 0;
              return TextButton(
                onPressed: hasUnread ? () => context.read<NotificationsBloc>().add(MarkAllNotificationsReadEvent()) : null,
                child: Text(context.l10n.markAllRead),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationsBloc, NotificationsState>(
        builder: (context, state) => ContentReveal(
          ready: !(state is NotificationsLoading || state is NotificationsInitial),
          child: Builder(builder: (context) {
          if (state is NotificationsLoading || state is NotificationsInitial) {
            return const Center(child: AppLoader());
          }
          if (state is NotificationsError) {
            return EmptyState(
              icon: Icons.cloud_off_outlined,
              title: context.l10n.couldntLoadNotifications,
              message: state.message,
              actionLabel: context.l10n.tryAgain,
              onAction: () => context.read<NotificationsBloc>().add(LoadNotificationsEvent()),
            );
          }
          final loaded = state as NotificationsLoaded;
          if (loaded.items.isEmpty) {
            return EmptyState(
              icon: Icons.notifications_none,
              title: context.l10n.allCaughtUp,
              message: context.l10n.allCaughtUpMessage,
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<NotificationsBloc>().add(LoadNotificationsEvent());
              await Future<void>.delayed(const Duration(milliseconds: 800));
            },
            child: ListView.separated(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: loaded.items.length + (loaded.hasMore ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == loaded.items.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: AppLoader()),
                  );
                }
                final item = loaded.items[index];
                // A heading where the list moves on to an older group (Today / This week / Earlier).
                final group = _group(item.createdAt);
                final startsGroup = index == 0 || _group(loaded.items[index - 1].createdAt) != group;
                final tile = _NotificationTile(notification: item, onTap: () => _open(context, item));
                if (!startsGroup) return tile;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(4, index == 0 ? 0 : 8, 4, 10),
                      child: Text(
                        switch (group) {
                          0 => context.l10n.today,
                          1 => context.l10n.thisWeek,
                          _ => context.l10n.earlier,
                        },
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    tile,
                  ],
                );
              },
            ),
          );
        })),
      ),
    );
  }
}

/// 0 today, 1 within the last 7 days, 2 earlier (or unknown).
int _group(DateTime? at) {
  if (at == null) return 2;
  final now = DateTime.now();
  final local = at.toLocal();
  if (local.year == now.year && local.month == now.month && local.day == now.day) return 0;
  return now.difference(local).inDays < 7 ? 1 : 2;
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  IconData get _icon {
    final text = '${notification.kind ?? ''} ${notification.title}'.toLowerCase();
    if (text.contains('interview')) return Icons.event_available_outlined;
    if (text.contains('assessment')) return Icons.quiz_outlined;
    if (text.contains('auto')) return Icons.auto_awesome_outlined;
    if (text.contains('application') || text.contains('reply')) return Icons.description_outlined;
    if (text.contains('job') || text.contains('alert')) return Icons.work_outline;
    if (text.contains('balance') || text.contains('payment')) return Icons.account_balance_wallet_outlined;
    return Icons.notifications_none;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unread = !notification.read;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: unread ? AppTheme.primaryColor.withValues(alpha: 0.06) : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_icon, size: 22, color: Theme.of(context).colorScheme.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: unread ? FontWeight.w800 : FontWeight.w600, fontSize: 15),
                    ),
                    if (notification.message.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        notification.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, height: 1.3, color: scheme.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      localizedAgo(context.l10n, notification.createdAt),
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (unread)
                Container(
                  margin: const EdgeInsets.only(left: 8, top: 4),
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(color: AppTheme.primaryColor, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
