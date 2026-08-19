abstract class NotificationsEvent {}

class LoadNotifications extends NotificationsEvent {}

class DeleteNotification extends NotificationsEvent {
  final String id;
  DeleteNotification(this.id);
}

class SelectAllNotifications extends NotificationsEvent {}

class ClearAllNotifications extends NotificationsEvent {}

class SelectNotification extends NotificationsEvent {
  final String id;
  SelectNotification(this.id);
}

class DeleteSelectedNotification extends NotificationsEvent {
  final List<String> ids;
  DeleteSelectedNotification(this.ids);
}

class DeleteAllNotifications extends NotificationsEvent {}
