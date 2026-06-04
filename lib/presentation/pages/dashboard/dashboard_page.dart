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
          if (state is DashboardLoaded) return _DashboardContent(stats: state.stats, user: user);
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
  final dynamic user;
  const _DashboardContent({required this.stats, required this.user});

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
          _RecentActivity(),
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
    final actions = user?.isUser == true
        ? [
      _QuickAction(icon: Icons.add_circle_outline, label: 'Create Ticket', onTap: () => context.push('/tickets/create')),
      _QuickAction(icon: Icons.list_alt, label: 'My Tickets', onTap: () => context.go(AppRoutes.tickets)),
      _QuickAction(icon: Icons.track_changes, label: 'Track Status', onTap: () => context.go(AppRoutes.tickets)),
    ]
        : [
      _QuickAction(icon: Icons.inbox, label: 'All Tickets', onTap: () => context.go(AppRoutes.tickets)),
      _QuickAction(icon: Icons.assignment_ind, label: 'My Assigned', onTap: () => context.go(AppRoutes.tickets)),
      _QuickAction(icon: Icons.bar_chart, label: 'Statistics', onTap: () {}),
    ];

    return Row(children: actions.map((a) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: a))).toList());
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
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      ('Ticket #1023 updated to In Progress', '2 min ago', Icons.update, AppTheme.warningColor),
      ('New comment on Ticket #1021', '15 min ago', Icons.comment, AppTheme.infoColor),
      ('Ticket #1019 resolved', '1 hr ago', Icons.check_circle, AppTheme.successColor),
    ];
    return Card(
      child: Column(
        children: items.asMap().entries.map((e) {
          final idx = e.key;
          final item = e.value;
          return Column(children: [
            ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: item.$3 == AppTheme.warningColor
                    ? AppTheme.warningColor.withOpacity(0.12)
                    : item.$4.withOpacity(0.12),
                child: Icon(item.$3, color: item.$4, size: 16),
              ),
              title: Text(item.$1, style: const TextStyle(fontSize: 13)),
              subtitle: Text(item.$2, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
            ),
            if (idx < items.length - 1) const Divider(height: 1, indent: 16),
          ]);
        }).toList(),
      ),
    );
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
