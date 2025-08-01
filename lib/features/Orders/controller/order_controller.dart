import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderState {
  final String? selectedOrderId;

  const OrderState({this.selectedOrderId});

  OrderState copyWith({String? selectedOrderId}) {
    return OrderState(selectedOrderId: selectedOrderId ?? this.selectedOrderId);
  }
}

class OrderController extends StateNotifier<OrderState> {
  OrderController() : super(const OrderState());

  void selectOrder(String orderId) {
    state = state.copyWith(selectedOrderId: orderId);
  }

  void clearSelection() {
    state = const OrderState();
  }
}

final orderControllerProvider =
    StateNotifierProvider<OrderController, OrderState>(
      (ref) => OrderController(),
    );
