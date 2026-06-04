import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';

abstract class NotificationEvent extends Equatable {
  @override List<Object?> get props => [];
}
class NotificationsRequested extends NotificationEvent {}
class NotificationMarkRead extends NotificationEvent {
  final String id;
  NotificationMarkRead(this.id);
  @override List<Object> get props => [id];
}
class NotificationMarkAllRead extends NotificationEvent {}

abstract class NotificationState extends Equatable {
  @override List<Object?> get props => [];
}
class NotificationInitial extends NotificationState {}
class NotificationLoading extends NotificationState {}
class NotificationLoaded extends NotificationState {
  final List<NotificationEntity> notifications;
  NotificationLoaded(this.notifications);
  @override List<Object> get props => [notifications];
}
class NotificationError extends NotificationState {
  final String message;
  NotificationError(this.message);
  @override List<Object> get props => [message];
}

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotificationsUseCase _getNotifications;
  final MarkNotificationReadUseCase _markRead;
  final MarkAllNotificationsReadUseCase _markAllRead;

  NotificationBloc({
    required GetNotificationsUseCase getNotifications,
    required MarkNotificationReadUseCase markRead,
    required MarkAllNotificationsReadUseCase markAllRead,
  }) : _getNotifications = getNotifications, _markRead = markRead, _markAllRead = markAllRead,
        super(NotificationInitial()) {
    on<NotificationsRequested>((event, emit) async {
      emit(NotificationLoading());
      final result = await _getNotifications();
      result.fold((f) => emit(NotificationError(f.message)), (n) => emit(NotificationLoaded(n)));
    });
    on<NotificationMarkRead>((event, emit) async {
      await _markRead(event.id);
      add(NotificationsRequested());
    });
    on<NotificationMarkAllRead>((event, emit) async {
      await _markAllRead();
      add(NotificationsRequested());
    });
  }
}
