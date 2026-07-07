import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/dashboard/dashboard_bloc.dart';
import '../blocs/statistics/statistics_bloc.dart';
import '../blocs/notification/notification_bloc.dart';
import '../blocs/ticket/ticket_bloc.dart';
import '../../core/di/injection.dart';
import '../../core/router/app_router.dart';

class MainShellPage extends StatelessWidget {
  final Widget child;
  const MainShellPage({super.key, required this.child});

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/tickets')) return 1;
    if (location.startsWith('/notifications')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _selectedIndex(context);
    final authState = context.read<AuthBloc>().state;
    final isStaff = authState is AuthAuthenticated &&
        (authState.user.isHelpdesk || authState.user.isAdmin);

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<DashboardBloc>()),
        BlocProvider(create: (_) => getIt<StatisticsBloc>()),
        BlocProvider(create: (_) => getIt<TicketBloc>()),
        BlocProvider(create: (_) => getIt<NotificationBloc>()),
      ],
      child: Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: idx,
          onDestinationSelected: (i) {
            switch (i) {
              case 0: context.go(AppRoutes.dashboard); break;
              case 1: context.go(AppRoutes.tickets); break;
              case 2: context.go(AppRoutes.notifications); break;
              case 3: context.go(AppRoutes.profile); break;
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: const Icon(Icons.confirmation_number_outlined),
              selectedIcon: const Icon(Icons.confirmation_number),
              label: isStaff ? 'All Tickets' : 'My Tickets',
            ),
            const NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'Alerts',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}