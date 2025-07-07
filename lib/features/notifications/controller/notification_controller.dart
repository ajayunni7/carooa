import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/notification_model.dart';
import 'notification_state.dart';

class NotificationController extends StateNotifier<NotificationState> {
  NotificationController() : super(NotificationState());

  // Simulate API call
  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true);

    await Future.delayed(const Duration(seconds: 1)); // simulate delay

    try {
      final mockData = [
        NotificationModel(
          id: '1',
          title: 'Order Confirmed',
          message: 'Your order #24568 has been confirmed.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
        ),
        NotificationModel(
          id: '2',
          title: 'Order Cancelled',
          message: 'We have canceled order #24566.',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        NotificationModel(
          id: '3',
          title: 'Thank you!',
          message: 'Thanks for shopping with us.',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];

      state = state.copyWith(notifications: mockData, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load notifications',
      );
    }
  }

  void markAsRead(String id) {
    final updated =
        state.notifications.map((n) {
          if (n.id == id) {
            return n.copyWith(isRead: true);
          }
          return n;
        }).toList();

    state = state.copyWith(notifications: updated);
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>(
      (ref) => NotificationController(),
    );
