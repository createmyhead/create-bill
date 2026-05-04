import 'product.dart';
import 'product_unit_price.dart';

class CartItem {
  const CartItem({
    required this.productId,
    required this.barcode,
    required this.name,
    required this.unitName,
    required this.unitPrice,
    required this.quantity,
  });

  final int? productId;
  final String barcode;
  final String name;
  final String unitName;
  final int unitPrice;
  final int quantity;

  String get lineKey => '$barcode::$unitName';

  int get lineTotal => unitPrice * quantity;

  factory CartItem.fromProductUnit(Product product, ProductUnitPrice unit) {
    return CartItem(
      productId: product.id,
      barcode: product.barcode,
      name: product.name,
      unitName: unit.unitName,
      unitPrice: unit.price,
      quantity: 1,
    );
  }

  factory CartItem.fromProduct(Product product) {
    return CartItem.fromProductUnit(product, product.defaultUnitPrice);
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      barcode: barcode,
      name: name,
      unitName: unitName,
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
      'unit_name': unitName,
      'unit_price': unitPrice,
      'quantity': quantity,
      'line_total': lineTotal,
    };
  }
}
