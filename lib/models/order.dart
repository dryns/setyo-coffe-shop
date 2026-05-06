import 'product.dart';

class OrderItem {
  final Product product;
  final int quantity;

  const OrderItem({required this.product, required this.quantity});

  int get subtotal => product.price * quantity;
}

class Order {
  final String buyerName;
  final String address;
  final String note;
  final String paymentMethod;
  final List<OrderItem> items;
  final int total;
  final DateTime createdAt;

  const Order({
    required this.buyerName,
    required this.address,
    required this.note,
    required this.paymentMethod,
    required this.items,
    required this.total,
    required this.createdAt,
  });
}
