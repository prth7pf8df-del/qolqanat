import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/features/notifications/data/push_notification_service.dart';

void main() {
  test('notification taps route to order details', () {
    expect(notificationRouteFor({'order_id': '37'}), '/order/37');
  });

  test('chat notification taps route to conversation with encoded title', () {
    expect(
      notificationRouteFor({'conversation_id': '12', 'title': 'New chat'}),
      '/chat/12?title=New+chat',
    );
  });

  test('notification without a supported resource opens notifications', () {
    expect(notificationRouteFor(const {}), '/notifications');
  });
}
