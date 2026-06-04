import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/notification/notification_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/entities.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});
  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(NotificationsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationBloc>().add(NotificationMarkAllRead()),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) return const Center(child: CircularProgressIndicator());
          if (state is NotificationError) return Center(child: Text(state.message));
          if (state is NotificationLoaded) {
            if (state.notifications.isEmpty) {
              return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.notifications_none, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
                const SizedBox(height: 16),
                const Text('No notifications yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ]));
            }
            return RefreshIndicator(
              onRefresh: () async => context.read<NotificationBloc>().add(NotificationsRequested()),
              child: ListView.separated(
                itemCount: state.notifications.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
                itemBuilder: (_, i) => _NotificationTile(notification: state.notifications[i]),
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationEntity notification;
  const _NotificationTile({required this.notification});

  IconData get _icon {
    switch (notification.type) {
      case 'ticket_assigned': return Icons.assignment_ind;
      case 'comment_added': return Icons.comment;
      default: return Icons.update;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.read<NotificationBloc>().add(NotificationMarkRead(notification.id));
        if (notification.relatedTicketId != null) {
          context.push('/tickets/${notification.relatedTicketId}');
        }
      },
      child: Container(
        color: notification.isRead ? null : AppTheme.primaryColor.withOpacity(0.04),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(_icon, color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(notification.title,
                  style: TextStyle(fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700, fontSize: 14))),
              if (!notification.isRead)
                Container(width: 8, height: 8, decoration: BoxDecoration(
                    color: AppTheme.primaryColor, shape: BoxShape.circle)),
            ]),
            const SizedBox(height: 4),
            Text(notification.body,
                style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.65))),
            const SizedBox(height: 4),
            Text(timeago.format(notification.createdAt),
                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45))),
          ])),
        ]),
      ),
    );
  }
}
