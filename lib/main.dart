import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/blocs/auth/auth_bloc.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthBloc _authBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>()..add(AuthCheckRequested());

    _router = GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final authState = _authBloc.state;
        final isAuthenticated = authState is AuthAuthenticated;
        final isAuthRoute =
            state.fullPath == '/login' ||
                state.fullPath == '/register' ||
                state.fullPath == '/forgot-password' ||
                state.fullPath == '/';

        if (!isAuthenticated && !isAuthRoute) return '/login';
        if (isAuthenticated && state.fullPath == '/login') return '/dashboard';
        return null;
      },
      refreshListenable: GoRouterRefreshStream(_authBloc.stream),
      routes: AppRouter.routes,
    );
  }

  @override
  void dispose() {
    // Don't close authBloc here — it causes crash during logout
    // _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: MaterialApp.router(
        title: 'E-Ticketing Helpdesk',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}