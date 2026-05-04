import 'cart_item.dart';

class SaleReceipt {
  const SaleReceipt({
    required this.saleId,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
  });

  final int saleId;
  final List<CartItem> items;
  final int totalAmount;
  final DateTime createdAt;
}
