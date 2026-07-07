import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';

abstract class DashboardEvent extends Equatable {
  @override List<Object?> get props => [];
}
class DashboardStatsRequested extends DashboardEvent {}

abstract class DashboardState extends Equatable {
  @override List<Object?> get props => [];
}
class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}
class DashboardLoaded extends DashboardState {
  final DashboardStatsEntity stats;
  final List<DashboardActivityEntity> activities;

  DashboardLoaded({
    required this.stats,
    required this.activities,
  });

  @override
  List<Object?> get props => [
    stats,
    activities,
  ];
}
class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
  @override List<Object> get props => [message];
}

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardStatsUseCase _getStats;
  final GetRecentActivitiesUseCase _getActivities;

  DashboardBloc({
    required GetDashboardStatsUseCase getStats,
    required GetRecentActivitiesUseCase getActivities,
  })  : _getStats = getStats,
        _getActivities = getActivities,
        super(DashboardInitial()) {
    on<DashboardStatsRequested>(_onRequested);
  }

  Future<void> _onRequested(
      DashboardStatsRequested event,
      Emitter<DashboardState> emit,
      ) async {
    emit(DashboardLoading());

    final statsResult = await _getStats();
    final activityResult = await _getActivities();

    statsResult.fold(
          (failure) {
        emit(DashboardError(failure.message));
      },
          (stats) {
        activityResult.fold(
              (_) {
            emit(
              DashboardLoaded(
                stats: stats,
                activities: const [],
              ),
            );
          },
              (activities) {
            emit(
              DashboardLoaded(
                stats: stats,
                activities: activities,
              ),
            );
          },
        );
      },
    );
  }
}