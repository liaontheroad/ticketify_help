import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/dashboard/dashboard_bloc.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/entities.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(DashboardStatsRequested());
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, ${user?.name.split(' ').first ?? 'User'}!',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            Text(
              user?.role.toUpperCase() ?? '',
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.go(AppRoutes.notifications),
          ),
        ],
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) return const _DashboardSkeleton();
          if (state is DashboardError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.error_outline, size: 48, color: AppTheme.dangerColor),
              const SizedBox(height: 12),
              Text(state.message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.read<DashboardBloc>().add(DashboardStatsRequested()),
                child: const Text('Retry'),
              ),
            ]));
          }
          if (state is DashboardLoaded)
            return _DashboardContent(
              stats: state.stats,
              activities: state.activities,
              user: user,
            );
          return const SizedBox();
        },
      ),
      floatingActionButton: user?.isUser == true
          ? FloatingActionButton.extended(
        onPressed: () => context.push('/tickets/create'),
        icon: const Icon(Icons.add),
        label: const Text('New Ticket'),
      )
          : null,
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardStatsEntity stats;
  final List<DashboardActivityEntity> activities;
  final dynamic user;

  const _DashboardContent({
    required this.stats,
    required this.activities,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => context.read<DashboardBloc>().add(DashboardStatsRequested()),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle('Overview'),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _StatCard(label: 'Total Tickets', value: stats.totalTickets, color: AppTheme.primaryColor, icon: Icons.confirmation_number),
              _StatCard(label: 'Open', value: stats.openTickets, color: AppTheme.infoColor, icon: Icons.folder_open),
              _StatCard(label: 'In Progress', value: stats.inProgressTickets, color: AppTheme.warningColor, icon: Icons.hourglass_empty),
              _StatCard(label: 'Resolved', value: stats.resolvedTickets, color: AppTheme.successColor, icon: Icons.check_circle_outline),
            ],
          ),
          const SizedBox(height: 24),
          _SectionTitle('Quick Actions'),
          const SizedBox(height: 12),
          _QuickActions(user: user),
          const SizedBox(height: 24),
          _SectionTitle('Recent Activity'),
          const SizedBox(height: 12),
          _RecentActivity(
            activities: activities,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600));
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: color, size: 22),
            Text('$value', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: color)),
          ]),
          Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final dynamic user;
  const _QuickActions({required this.user});

  @override
  Widget build(BuildContext context) {
    List<_QuickAction> actions;

    if (user?.isUser == true) {
      actions = [
        _QuickAction(
          icon: Icons.add_circle_outline,
          label: 'Create Ticket',
          onTap: () => context.push('/tickets/create'),
        ),
        _QuickAction(
          icon: Icons.list_alt,
          label: 'My Tickets',
          onTap: () => context.go(AppRoutes.tickets),
        ),
        _QuickAction(
          icon: Icons.track_changes,
          label: 'Track Status',
          onTap: () => context.go(AppRoutes.tickets),
        ),
      ];
    } else if (user?.isAdmin == true) {
      actions = [
        _QuickAction(
          icon: Icons.inbox,
          label: 'All Tickets',
          onTap: () => context.go(AppRoutes.tickets),
        ),
        _QuickAction(
          icon: Icons.person_add_alt_1,
          label: 'Assign Tickets',
          onTap: () => context.go(AppRoutes.tickets),
        ),
        _QuickAction(
          icon: Icons.bar_chart,
          label: 'Statistics',
          onTap: () => context.push(AppRoutes.statistics),
        ),
        _QuickAction(
          icon: Icons.people,
          label: 'Manage Users',
          onTap: () => context.push('/users'),
        ),
      ];
    } else {
      actions = [
        _QuickAction(
          icon: Icons.inbox,
          label: 'All Tickets',
          onTap: () => context.go(AppRoutes.tickets),
        ),
        _QuickAction(
          icon: Icons.assignment_ind,
          label: 'My Assigned',
          onTap: () => context.go(AppRoutes.tickets),
        ),
        _QuickAction(
          icon: Icons.bar_chart,
          label: 'Statistics',
          onTap: () => context.push(AppRoutes.statistics),
        ),
      ];
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      itemBuilder: (context, index) {
        return actions[index];
      },
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  final List<DashboardActivityEntity> activities;

  const _RecentActivity({
    required this.activities,
  });

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text("No recent activity."),
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: activities.asMap().entries.map((entry) {
          final index = entry.key;
          final activity = entry.value;

          return Column(
            children: [
              ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor:
                  _activityColor(activity.eventType).withOpacity(.12),
                  child: Icon(
                    _activityIcon(activity.eventType),
                    color: _activityColor(activity.eventType),
                    size: 16,
                  ),
                ),
                title: Text(
                  activity.description,
                  style: const TextStyle(fontSize: 13),
                ),
                subtitle: Text(
                  "${activity.performedBy ?? 'System'} • ${_timeAgo(activity.createdAt)}",
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(.5),
                  ),
                ),
              ),
              if (index != activities.length - 1)
                const Divider(height: 1, indent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  IconData _activityIcon(String type) {
    switch (type) {
      case 'created':
        return Icons.add_circle;

      case 'assigned':
        return Icons.person_add;

      case 'comment':
        return Icons.comment;

      case 'status_changed':
        return Icons.sync;

      case 'resolved':
        return Icons.check_circle;

      default:
        return Icons.history;
    }
  }

  Color _activityColor(String type) {
    switch (type) {
      case 'created':
        return Colors.blue;

      case 'assigned':
        return Colors.deepPurple;

      case 'comment':
        return Colors.orange;

      case 'status_changed':
        return Colors.teal;

      case 'resolved':
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);

    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} min ago";
    if (diff.inHours < 24) return "${diff.inHours} hour(s) ago";

    return "${diff.inDays} day(s) ago";
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.5,
          children: List.generate(4, (_) => Card(child: const SizedBox())),
        ),
      ],
    );
  }
}
