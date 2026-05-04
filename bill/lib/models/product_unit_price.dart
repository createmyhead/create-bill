class ProductUnitPrice {
  const ProductUnitPrice({
    this.id,
    this.productId,
    required this.unitName,
    required this.price,
    this.sortOrder = 0,
  });

  final int? id;
  final int? productId;
  final String unitName;
  final int price;
  final int sortOrder;

  static const defaultUnitName = 'Đơn vị';

  ProductUnitPrice copyWith({
    int? id,
    int? productId,
    String? unitName,
    int? price,
    int? sortOrder,
  }) {
    return ProductUnitPrice(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      unitName: unitName ?? this.unitName,
      price: price ?? this.price,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  factory ProductUnitPrice.fromMap(Map<String, Object?> map) {
    return ProductUnitPrice(
      id: map['id'] as int?,
      productId: map['product_id'] as int?,
      unitName: map['unit_name'] as String,
      price: map['price'] as int,
      sortOrder: map['sort_order'] as int? ?? 0,
    );
  }

  Map<String, Object?> toMap(int targetProductId) {
    return <String, Object?>{
      'product_id': targetProductId,
      'unit_name': unitName.trim(),
      'price': price,
      'sort_order': sortOrder,
    };
  }

  factory ProductUnitPrice.fromShareJson(Map<String, Object?> json) {
    final unitName = '${json['unitName'] ?? json['unit_name'] ?? ''}'.trim();
    final price = _parsePrice(json['price']);

    if (unitName.isEmpty) {
      throw const FormatException('Ten don vi khong hop le');
    }
    if (price < 0) {
      throw const FormatException('Gia don vi khong hop le');
    }

    return ProductUnitPrice(
      unitName: unitName,
      price: price,
      sortOrder: _parseSortOrder(json['sortOrder'] ?? json['sort_order']),
    );
  }

  Map<String, Object?> toShareJson() {
    return <String, Object?>{
      'unitName': unitName,
      'price': price,
      'sortOrder': sortOrder,
    };
  }

  static int _parsePrice(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return int.parse('$value');
  }

  static int _parseSortOrder(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return int.tryParse('$value') ?? 0;
  }
}
