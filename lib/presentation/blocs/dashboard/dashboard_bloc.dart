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
  DashboardLoaded(this.stats);
  @override List<Object> get props => [stats];
}
class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
  @override List<Object> get props => [message];
}

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardStatsUseCase _getStats;
  DashboardBloc({required GetDashboardStatsUseCase getStats})
      : _getStats = getStats, super(DashboardInitial()) {
    on<DashboardStatsRequested>((event, emit) async {
      emit(DashboardLoading());
      final result = await _getStats();
      result.fold((f) => emit(DashboardError(f.message)), (s) => emit(DashboardLoaded(s)));
    });
  }
}
