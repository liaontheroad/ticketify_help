import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/network/api_client.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/ticket_repository_impl.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/usecases/usecases.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/ticket/ticket_bloc.dart';
import '../../presentation/blocs/dashboard/dashboard_bloc.dart';
import '../../presentation/blocs/notification/notification_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // ── External ───────────────────────────────────────────────────────────────
  getIt.registerLazySingleton(() => const FlutterSecureStorage());
  getIt.registerLazySingleton(() => ApiClient(getIt()));

  // ── Repositories ───────────────────────────────────────────────────────────
  getIt.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<TicketRepository>(
        () => TicketRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<NotificationRepository>(
        () => NotificationRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<DashboardRepository>(
        () => DashboardRepositoryImpl(getIt()),
  );

  // ── Auth Use Cases ─────────────────────────────────────────────────────────
  getIt.registerLazySingleton(() => LoginUseCase(getIt()));
  getIt.registerLazySingleton(() => RegisterUseCase(getIt()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt()));
  getIt.registerLazySingleton(() => ResetPasswordUseCase(getIt()));
  getIt.registerLazySingleton(() => GetCurrentUserUseCase(getIt()));

  // ── Ticket Use Cases ───────────────────────────────────────────────────────
  getIt.registerLazySingleton(() => GetTicketsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetTicketByIdUseCase(getIt()));
  getIt.registerLazySingleton(() => CreateTicketUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateTicketStatusUseCase(getIt()));
  getIt.registerLazySingleton(() => AssignTicketUseCase(getIt()));
  getIt.registerLazySingleton(() => GetCommentsUseCase(getIt()));
  getIt.registerLazySingleton(() => AddCommentUseCase(getIt()));

  // ── Dashboard Use Cases ────────────────────────────────────────────────────
  getIt.registerLazySingleton(() => GetDashboardStatsUseCase(getIt()));

  // ── Notification Use Cases ─────────────────────────────────────────────────
  getIt.registerLazySingleton(() => GetNotificationsUseCase(getIt()));
  getIt.registerLazySingleton(() => MarkNotificationReadUseCase(getIt()));
  getIt.registerLazySingleton(() => MarkAllNotificationsReadUseCase(getIt()));

  // ── BLoCs ──────────────────────────────────────────────────────────────────
  getIt.registerFactory(() => AuthBloc(
    loginUseCase:           getIt(),
    registerUseCase:        getIt(),
    logoutUseCase:          getIt(),
    resetPasswordUseCase:   getIt(),
    getCurrentUserUseCase:  getIt(),
  ));
  getIt.registerFactory(() => TicketBloc(
    getTickets:    getIt(),
    getTicketById: getIt(),
    createTicket:  getIt(),
    updateStatus:  getIt(),
    assignTicket:  getIt(),
    getComments:   getIt(),
    addComment:    getIt(),
  ));
  getIt.registerFactory(() => DashboardBloc(getStats: getIt()));
  getIt.registerFactory(() => NotificationBloc(
    getNotifications: getIt(),
    markRead:         getIt(),
    markAllRead:      getIt(),
  ));
}
