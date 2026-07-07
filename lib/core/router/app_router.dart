import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/auth/forgot_password_page.dart';
import '../../presentation/pages/auth/splash_page.dart';
import '../../presentation/pages/dashboard/dashboard_page.dart';
import '../../presentation/pages/statistics/statistics_page.dart';
import '../../presentation/pages/ticket/ticket_list_page.dart';
import '../../presentation/pages/ticket/ticket_detail_page.dart';
import '../../presentation/pages/ticket/create_ticket_page.dart';
import '../../presentation/pages/notification/notification_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/pages/main_shell_page.dart';
import '../../presentation/pages/user/user_list_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../di/injection.dart';
import '../../presentation/blocs/user/user_bloc.dart';

class AppRoutes {
  static const String splash        = '/';
  static const String login         = '/login';
  static const String register      = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard     = '/dashboard';
  static const String statistics    = '/statistics';
  static const String tickets       = '/tickets';
  static const String createTicket  = '/tickets/create';
  static const String notifications = '/notifications';
  static const String profile       = '/profile';
}

class AppRouter {
  static List<RouteBase> get routes => [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, __) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, __) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (_, __) => const RegisterPage(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (_, __) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/users',
      builder: (_, __) => BlocProvider(
        create: (_) => getIt<UserBloc>(),
        child: const UserListPage(),
      ),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShellPage(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, __) => const DashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.statistics,
          builder: (_, __) => const StatisticsPage(),
        ),
        GoRoute(
          path: AppRoutes.tickets,
          builder: (_, __) => const TicketListPage(),
          routes: [
            GoRoute(
              path: 'create',
              builder: (_, __) => const CreateTicketPage(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) => TicketDetailPage(
                ticketId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (_, __) => const NotificationPage(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, __) => const ProfilePage(),
        ),
      ],
    ),
  ];
}

// Converts a BLoC stream into a Listenable for GoRouter to refresh on state change
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}