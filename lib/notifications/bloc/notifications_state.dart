import 'package:bloc_examples/notifications/models/notification_model.dart';

class NotificationsState {
  final bool isLoading;
  final bool error;
  final bool isDeleteLoading;
  final List<NotificationModel> notifications;
  final bool isLastNotification;
  final bool isAllSelected;
  final List<String> selectedIds;
  final String? selectedId;

  NotificationsState({
    this.isLoading = false,
    this.error = false,
    this.isDeleteLoading = false,
    this.notifications = const [],
    this.isLastNotification = false,
    this.isAllSelected = false,
    this.selectedId,
    this.selectedIds = const [],
  });

  NotificationsState copyWith({
    bool? isLoading,
    bool? error,
    bool? isDeleteLoading,
    List<NotificationModel>? notifications,
    bool? isLastNotification,
    bool? isAllSelected,
    List<String>? selectedIds,
    String? selectedId,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      notifications: notifications ?? this.notifications,
      isLastNotification: isLastNotification ?? this.isLastNotification,
      isDeleteLoading: isDeleteLoading ?? this.isDeleteLoading,
      isAllSelected: isAllSelected ?? this.isAllSelected,
      selectedId: selectedId ?? this.selectedId,
      selectedIds: selectedIds ?? this.selectedIds,
    );
  }
}
