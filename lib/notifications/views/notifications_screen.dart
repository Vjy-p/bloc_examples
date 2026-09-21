import 'package:bloc_examples/notifications/bloc/notifications_bloc.dart';
import 'package:bloc_examples/notifications/bloc/notifications_event.dart';
import 'package:bloc_examples/notifications/bloc/notifications_state.dart';
import 'package:bloc_examples/notifications/views/notification_tile.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paginated_list/paginated_list.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        return AuroraScaffold(
          title: "Notifications",
          isSecondary: true,
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator.adaptive())
              : state.error
              ? Center(
                  child: Column(
                    spacing: 20,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Something went wrong!",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.muted,
                        ),
                      ),
                      CustomButton(
                        label: "Retry",
                        onPressed: () {
                          context.read<NotificationsBloc>().add(
                            LoadNotifications(),
                          );
                        },
                      ),
                    ],
                  ),
                )
              : PaginatedList(
                  items: state.notifications,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                  isLastPage: state.isLastNotification,
                  isRecentSearch: false,
                  loadingIndicator: const Padding(
                    padding: EdgeInsetsGeometry.all(20),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                  onLoadMore: (index) {
                    context.read<NotificationsBloc>().add(LoadNotifications());
                  },
                  builder: (conxt, index) {
                    final notification = state.notifications[index];
                    return NotificationTile(notification: notification);
                  },
                ),
        );
      },
    );
  }
}
