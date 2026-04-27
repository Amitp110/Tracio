import 'package:tracivo/features/order/model/order_product.dart';

class OrderItem {
  final OrderProduct product;
  final int quantity;

  const OrderItem({required this.product, required this.quantity});

  OrderItem copyWith({OrderProduct? product, int? quantity}) {
    return OrderItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  double get subTotal => product.price * quantity;

  double get gstAmount => subTotal * product.gstRate;

  double get grandTotal => subTotal + gstAmount;
}
