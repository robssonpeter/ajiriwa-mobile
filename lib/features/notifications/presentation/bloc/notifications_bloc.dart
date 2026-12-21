import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => [];
}

class LoadNotificationsEvent extends NotificationsEvent {}

class LoadMoreNotificationsEvent extends NotificationsEvent {}

class MarkNotificationReadEvent extends NotificationsEvent {
  final String id;
  const MarkNotificationReadEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class MarkAllNotificationsReadEvent extends NotificationsEvent {}

abstract class NotificationsState extends Equatable {
  const NotificationsState();
  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<AppNotification> items;
  final bool hasMore;
  final bool loadingMore;

  const NotificationsLoaded(this.items, {this.hasMore = false, this.loadingMore = false});

  int get unreadCount => items.where((n) => !n.read).length;

  @override
  List<Object?> get props => [items, hasMore, loadingMore];
}

class NotificationsError extends NotificationsState {
  final String message;
  const NotificationsError(this.message);
  @override
  List<Object?> get props => [message];
}

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationRepository repository;
  int _page = 1;

  NotificationsBloc({required this.repository}) : super(NotificationsInitial()) {
    on<LoadNotificationsEvent>(_onLoad);
    on<LoadMoreNotificationsEvent>(_onLoadMore);
    on<MarkNotificationReadEvent>(_onMarkRead);
    on<MarkAllNotificationsReadEvent>(_onMarkAll);
  }

  Future<void> _onLoad(LoadNotificationsEvent event, Emitter<NotificationsState> emit) async {
    final current = state;
    if (current is! NotificationsLoaded) emit(NotificationsLoading());

    _page = 1;
    final result = await repository.getPage(1);
    result.fold(
      (failure) => emit(current is NotificationsLoaded ? current : NotificationsError(failure.message)),
      (page) => emit(NotificationsLoaded(page.items, hasMore: page.hasMore)),
    );
  }

  Future<void> _onLoadMore(LoadMoreNotificationsEvent event, Emitter<NotificationsState> emit) async {
    final current = state;
    if (current is! NotificationsLoaded || !current.hasMore || current.loadingMore) return;

    emit(NotificationsLoaded(current.items, hasMore: true, loadingMore: true));
    final result = await repository.getPage(_page + 1);
    result.fold(
      (_) => emit(NotificationsLoaded(current.items, hasMore: true)),
      (page) {
        _page += 1;
        emit(NotificationsLoaded([...current.items, ...page.items], hasMore: page.hasMore));
      },
    );
  }

  Future<void> _onMarkRead(MarkNotificationReadEvent event, Emitter<NotificationsState> emit) async {
    final current = state;
    if (current is! NotificationsLoaded) return;

    // Optimistic: the dot disappears at once; the server call follows.
    emit(NotificationsLoaded(
      [for (final n in current.items) n.id == event.id ? n.markedRead() : n],
      hasMore: current.hasMore,
    ));
    await repository.markRead(event.id);
  }

  Future<void> _onMarkAll(MarkAllNotificationsReadEvent event, Emitter<NotificationsState> emit) async {
    final current = state;
    if (current is! NotificationsLoaded) return;

    emit(NotificationsLoaded(
      [for (final n in current.items) n.markedRead()],
      hasMore: current.hasMore,
    ));
    await repository.markAllRead();
  }
}
