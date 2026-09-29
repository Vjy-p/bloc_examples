import 'dart:developer';

import 'package:bloc_examples/notifications/bloc/notifications_event.dart';
import 'package:bloc_examples/notifications/bloc/notifications_state.dart';
import 'package:bloc_examples/notifications/data/notifications_services.dart';
import 'package:bloc_examples/notifications/models/notification_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsServices api = NotificationsServices();
  static const int _limit = 10;

  NotificationsBloc() : super(NotificationsState()) {
    on<LoadNotifications>(_loadNotifications);
    on<SelectNotification>(_onSelectNotification);
    on<SelectAllNotifications>(_onSelectAllNotifications);
    on<DeleteNotification>(_onDeleteNotification);
    on<DeleteSelectedNotification>(_onDeleteSelectedNotifications);
    on<DeleteAllNotifications>(_onDeleteAllNotifications);
  }

  Future<void> _loadNotifications(
    LoadNotifications event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isLoading: true,
          error: false,
          isLastNotification: false,
        ),
      );

      final index = state.notifications.length;
      List<NotificationModel> notifications = [];

      final resp = await api.loadNotifications(index: index, limit: _limit);

      if (resp['notifications'] != null) {
        // final Map<String, dynamic> data = jsonDecode(resp);

        final List respList = resp['notifications'] ?? [];

        notifications = respList
            .map((e) => NotificationModel.fromJson(e))
            .toList();
      }

      // log("get resp $notifications");

      return emit(
        notifications.isEmpty
            ? state.copyWith(
                isLoading: false,
                error: false,
                isLastNotification: true,
              )
            : state.copyWith(
                isLoading: false,
                error: false,
                notifications: [...state.notifications, ...notifications],
                isLastNotification: notifications.length < _limit,
              ),
      );
    } catch (e, stackTree) {
      log("error load notifications $e $stackTree");
      emit(
        state.copyWith(isLoading: false, error: true, isLastNotification: true),
      );
    }
  }

  Future<void> _onSelectNotification(
    SelectNotification event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final id = state.selectedId;
      List<String> notifys = List.from(state.selectedIds);

      if (id != null) {
        if (notifys.contains(id)) {
          notifys.remove(id);
        } else {
          notifys.add(id);
        }
      }

      return emit(
        state.copyWith(isLoading: false, error: false, selectedIds: notifys),
      );
    } catch (e, stackTree) {
      log("error select notifications $e $stackTree");
    }
  }

  Future<void> _onSelectAllNotifications(
    SelectAllNotifications event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      return emit(
        state.copyWith(
          isLoading: false,
          error: false,
          isAllSelected: !state.isAllSelected,
        ),
      );
    } catch (e, stackTree) {
      log("error all select notifications $e $stackTree");
    }
  }

  Future<bool> _onDeleteNotification(
    DeleteNotification event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      emit(state.copyWith(isDeleteLoading: true));

      final id = state.selectedId;

      final resp = await api.deleteNotificationByID(id ?? "");

      log("get delete resp $resp");

      if (resp['success']) {
        List<NotificationModel> notifys = List.from(state.notifications);

        notifys.removeWhere((element) => element.id == id);
        emit(
          state.copyWith(
            isDeleteLoading: false,
            isLoading: false,
            error: false,
            selectedId: null,
            notifications: notifys,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isDeleteLoading: false,
            isLoading: false,
            error: false,
          ),
        );
      }

      return resp['sucess'];
    } catch (e, stackTree) {
      log("error delete notifications $e $stackTree");
      emit(
        state.copyWith(isDeleteLoading: false, isLoading: false, error: false),
      );
      return false;
    }
  }

  Future<bool> _onDeleteSelectedNotifications(
    DeleteSelectedNotification event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      emit(state.copyWith(isDeleteLoading: true));

      List<String> ids = List.from(state.selectedIds);

      final resp = await api.deleteNotifications(ids: ids);

      log("get delete selected resp $resp");

      if (resp['sucess']) {
        List<NotificationModel> notifys = List.from(state.notifications);

        for (String v in ids) {
          notifys.removeWhere((element) => element.id == v);
        }

        emit(
          state.copyWith(
            isDeleteLoading: false,
            isLoading: false,
            error: false,
            selectedIds: [],
            notifications: notifys,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isDeleteLoading: false,
            isLoading: false,
            error: false,
          ),
        );
      }

      return resp['sucess'];
    } catch (e, stackTree) {
      log("error delete selected notifications $e $stackTree");
      emit(
        state.copyWith(isDeleteLoading: false, isLoading: false, error: false),
      );
      return false;
    }
  }

  Future<bool> _onDeleteAllNotifications(
    DeleteAllNotifications event,
    Emitter<NotificationsState> emit,
  ) async {
    if (!state.isAllSelected) {
      return false;
    }
    try {
      emit(state.copyWith(isDeleteLoading: true));

      final resp = await api.deleteAllNotifications();

      log("get delete all resp $resp");

      if (resp['sucess']) {
        emit(
          state.copyWith(
            isDeleteLoading: false,
            isLoading: false,
            error: false,
            selectedId: null,
            notifications: [],
          ),
        );
      } else {
        emit(
          state.copyWith(
            isDeleteLoading: false,
            isLoading: false,
            error: false,
          ),
        );
      }

      return resp['sucess'];
    } catch (e, stackTree) {
      log("error delete all notifications $e $stackTree");
      emit(
        state.copyWith(isDeleteLoading: false, isLoading: false, error: false),
      );
      return false;
    }
  }
}
