import 'product.dart';

class CartItem {
  const CartItem({
    required this.productId,
    required this.barcode,
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  final int? productId;
  final String barcode;
  final String name;
  final int unitPrice;
  final int quantity;

  int get lineTotal => unitPrice * quantity;

  factory CartItem.fromProduct(Product product) {
    return CartItem(
      productId: product.id,
      barcode: product.barcode,
      name: product.name,
      unitPrice: product.price,
      quantity: 1,
    );
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      barcode: barcode,
      name: name,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, Object?> toSaleItemMap(int saleId) {
    return <String, Object?>{
      'sale_id': saleId,
      'product_id': productId,
      'barcode': barcode,
      'name': name,
      'unit_price': unitPrice,
      'quantity': quantity,
      'line_total': lineTotal,
    };
  }
}
