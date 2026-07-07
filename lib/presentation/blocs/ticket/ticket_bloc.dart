import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/usecases.dart';

// ─── Events ───────────────────────────────────────────────────────────────────
abstract class TicketEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class TicketListRequested extends TicketEvent {
  final String? status;
  final String? priority;
  final bool refresh;
  TicketListRequested({this.status, this.priority, this.refresh = false});

  @override
  List<Object?> get props => [status, priority, refresh];
}

class TicketDetailRequested extends TicketEvent {
  final String ticketId;
  TicketDetailRequested(this.ticketId);

  @override
  List<Object> get props => [ticketId];
}

class TicketCreateRequested extends TicketEvent {
  final String title;
  final String description;
  final String category;
  final String priority;
  final List<String>? attachmentPaths;

  TicketCreateRequested({
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    this.attachmentPaths,
  });

  @override
  List<Object?> get props => [title, description, category, priority];
}

class TicketFinishRequested extends TicketEvent {
  final String ticketId;

  TicketFinishRequested({
    required this.ticketId,
  });

  @override
  List<Object?> get props => [ticketId];
}
class TicketDeleteRequested extends TicketEvent {
  final String ticketId;

  TicketDeleteRequested(this.ticketId);

  @override
  List<Object?> get props => [ticketId];
}

class TicketAssignRequested extends TicketEvent {
  final String ticketId;
  final String helpdeskId;
  TicketAssignRequested({required this.ticketId, required this.helpdeskId});

  @override
  List<Object> get props => [ticketId, helpdeskId];
}

class CommentAddRequested extends TicketEvent {
  final String ticketId;
  final String content;
  final List<String>? attachmentPaths;
  CommentAddRequested({
    required this.ticketId,
    required this.content,
    this.attachmentPaths,
  });

  @override
  List<Object?> get props => [ticketId, content];
}

// ─── States ───────────────────────────────────────────────────────────────────
abstract class TicketState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TicketInitial extends TicketState {}

class TicketLoading extends TicketState {}

class TicketListLoaded extends TicketState {
  final List<TicketEntity> tickets;
  final bool hasMore;
  final int currentPage;
  TicketListLoaded({
    required this.tickets,
    this.hasMore = false,
    this.currentPage = 1,
  });

  @override
  List<Object> get props => [tickets, hasMore, currentPage];
}

class TicketDetailLoaded extends TicketState {
  final TicketEntity ticket;
  final List<CommentEntity> comments;
  final List<TicketHistoryEntity> history;

  TicketDetailLoaded({
    required this.ticket,
    required this.comments,
    required this.history,
  });

  @override
  List<Object> get props => [
    ticket,
    comments,
    history,
  ];
}

class TicketCreated extends TicketState {
  final TicketEntity ticket;
  TicketCreated(this.ticket);
}

class TicketUpdated extends TicketState {
  final TicketEntity ticket;
  TicketUpdated(this.ticket);
}
class TicketDeleted extends TicketState {}

class TicketError extends TicketState {
  final String message;
  TicketError(this.message);

  @override
  List<Object> get props => [message];
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class TicketBloc extends Bloc<TicketEvent, TicketState> {
  final GetTicketsUseCase _getTickets;
  final GetTicketByIdUseCase _getTicketById;
  final CreateTicketUseCase _createTicket;
  final FinishTicketUseCase _finishTicket;
  final DeleteTicketUseCase _deleteTicket;
  final AssignTicketUseCase _assignTicket;
  final GetCommentsUseCase _getComments;
  final GetTicketHistoryUseCase _getTicketHistory;
  final AddCommentUseCase _addComment;

  TicketBloc({
    required GetTicketsUseCase getTickets,
    required GetTicketByIdUseCase getTicketById,
    required CreateTicketUseCase createTicket,
    required FinishTicketUseCase finishTicket,
    required DeleteTicketUseCase deleteTicket,
    required AssignTicketUseCase assignTicket,
    required GetCommentsUseCase getComments,
    required GetTicketHistoryUseCase getTicketHistory,
    required AddCommentUseCase addComment,
  })  : _getTickets = getTickets,
        _getTicketById = getTicketById,
        _createTicket = createTicket,
        _finishTicket = finishTicket,
        _deleteTicket = deleteTicket,
        _assignTicket = assignTicket,
        _getComments = getComments,
        _getTicketHistory = getTicketHistory,
        _addComment = addComment,
        super(TicketInitial()) {
    on<TicketListRequested>(_onListRequested);
    on<TicketDetailRequested>(_onDetailRequested);
    on<TicketCreateRequested>(_onCreateRequested);
    on<TicketFinishRequested>(_onFinishRequested);
    on<TicketDeleteRequested>(_onDeleteRequested);
    on<TicketAssignRequested>(_onAssignRequested);
    on<CommentAddRequested>(_onCommentAddRequested);
  }

  Future<void> _onListRequested(
      TicketListRequested event,
      Emitter<TicketState> emit,
      ) async {
    emit(TicketLoading());
    final result = await _getTickets(status: event.status, priority: event.priority);
    result.fold(
          (failure) => emit(TicketError(failure.message)),
          (tickets) => emit(TicketListLoaded(tickets: tickets)),
    );
  }

  Future<void> _onDetailRequested(
      TicketDetailRequested event,
      Emitter<TicketState> emit,
      ) async {
    emit(TicketLoading());

    final ticketResult = await _getTicketById(event.ticketId);

    await ticketResult.fold(
          (failure) async => emit(TicketError(failure.message)),
          (ticket) async {
        final commentsResult = await _getComments(ticket.id);
        final historyResult = await _getTicketHistory(ticket.id);

        final comments = commentsResult.fold(
              (_) => <CommentEntity>[],
              (list) => list,
        );

        final history = historyResult.fold(
              (_) => <TicketHistoryEntity>[],
              (list) => list,
        );

        emit(
          TicketDetailLoaded(
            ticket: ticket,
            comments: comments,
            history: history,
          ),
        );
      },
    );
  }

  Future<void> _onCreateRequested(
      TicketCreateRequested event,
      Emitter<TicketState> emit,
      ) async {
    emit(TicketLoading());
    final result = await _createTicket(
      title: event.title,
      description: event.description,
      category: event.category,
      priority: event.priority,
      attachmentPaths: event.attachmentPaths,
    );
    result.fold(
          (failure) => emit(TicketError(failure.message)),
          (ticket) => emit(TicketCreated(ticket)),
    );
  }

  Future<void> _onFinishRequested(
      TicketFinishRequested event,
      Emitter<TicketState> emit,
      ) async {
    final result = await _finishTicket(event.ticketId);

    result.fold(
          (failure) => emit(TicketError(failure.message)),
          (ticket){add(TicketDetailRequested(event.ticketId));}
    );
  }

  Future<void> _onDeleteRequested(
      TicketDeleteRequested event,
      Emitter<TicketState> emit,
      ) async {
    print("DELETE EVENT");

    final result = await _deleteTicket(event.ticketId);

    print("DELETE RESULT");

    result.fold(
          (failure) {
        print(failure.message);
        emit(TicketError(failure.message));
      },
          (_) {
        print("SUCCESS");
        emit(TicketDeleted());
      },
    );
  }

  Future<void> _onAssignRequested(
      TicketAssignRequested event,
      Emitter<TicketState> emit,
      ) async {
    final result = await _assignTicket(id: event.ticketId, helpdeskId: event.helpdeskId);
    result.fold(
          (failure) => emit(TicketError(failure.message)),
          (ticket) => emit(TicketUpdated(ticket)),
    );
  }

  Future<void> _onCommentAddRequested(
      CommentAddRequested event,
      Emitter<TicketState> emit,
      ) async {
    final result = await _addComment(
      ticketId: event.ticketId,
      content: event.content,
      attachmentPaths: event.attachmentPaths,
    );
    result.fold(
          (failure) => emit(TicketError(failure.message)),
          (_) => add(TicketDetailRequested(event.ticketId)),
    );
  }
}
