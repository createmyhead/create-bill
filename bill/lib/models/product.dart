import 'product_unit_price.dart';

class Product {
  const Product({
    this.id,
    required this.barcode,
    required this.name,
    required this.unitPrices,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  final int? id;
  final String barcode;
  final String name;
  final List<ProductUnitPrice> unitPrices;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  int get price => defaultUnitPrice.price;

  ProductUnitPrice get defaultUnitPrice {
    if (unitPrices.isEmpty) {
      return const ProductUnitPrice(
        unitName: ProductUnitPrice.defaultUnitName,
        price: 0,
      );
    }
    return unitPrices.first;
  }

  static String normalizeBarcode(String value) => value.trim();

  Product copyWith({
    int? id,
    String? barcode,
    String? name,
    List<ProductUnitPrice>? unitPrices,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      unitPrices: unitPrices ?? this.unitPrices,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  factory Product.fromMap(Map<String, Object?> map) {
    final legacyPrice = map['price'] as int? ?? 0;
    return Product(
      id: map['id'] as int?,
      barcode: map['barcode'] as String,
      name: map['name'] as String,
      unitPrices: <ProductUnitPrice>[
        ProductUnitPrice(
          productId: map['id'] as int?,
          unitName: ProductUnitPrice.defaultUnitName,
          price: legacyPrice,
        ),
      ],
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isActive: (map['is_active'] as int) == 1,
    );
  }

  Map<String, Object?> toMap({bool includeId = false}) {
    return <String, Object?>{
      if (includeId) 'id': id,
      'barcode': barcode,
      'name': name,
      'price': price,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromShareJson(Map<String, Object?> json) {
    final barcode = normalizeBarcode('${json['barcode'] ?? ''}');
    final name = '${json['name'] ?? ''}'.trim();
    final createdAt = _parseDate(json['createdAt'] ?? json['created_at']);
    final updatedAt = _parseDate(
      json['updatedAt'] ?? json['updated_at'] ?? json['createdAt'],
    );
    final unitPrices = _parseUnitPrices(json);

    if (barcode.isEmpty) {
      throw const FormatException('Ma vach khong hop le');
    }
    if (name.isEmpty) {
      throw const FormatException('Ten san pham khong hop le');
    }
    if (unitPrices.isEmpty) {
      throw const FormatException('San pham can it nhat mot don vi gia');
    }

    return Product(
      barcode: barcode,
      name: name,
      unitPrices: unitPrices,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
    );
  }

  Map<String, Object?> toShareJson() {
    return <String, Object?>{
      'barcode': barcode,
      'name': name,
      'price': price,
      'unitPrices': unitPrices.map((unit) => unit.toShareJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  static List<ProductUnitPrice> _parseUnitPrices(Map<String, Object?> json) {
    final rawUnits = json['unitPrices'] ?? json['unit_prices'];
    final units = <ProductUnitPrice>[];

    if (rawUnits is List) {
      for (final rawUnit in rawUnits) {
        if (rawUnit is! Map) {
          continue;
        }
        units.add(
          ProductUnitPrice.fromShareJson(Map<String, Object?>.from(rawUnit)),
        );
      }
    }

    if (units.isNotEmpty) {
      units.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return units;
    }

    final legacyPrice = _parsePrice(json['price']);
    return <ProductUnitPrice>[
      ProductUnitPrice(
        unitName: ProductUnitPrice.defaultUnitName,
        price: legacyPrice,
      ),
    ];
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

  static DateTime _parseDate(Object? value) {
    if (value == null) {
      throw const FormatException('Thoi gian khong hop le');
    }
    return DateTime.parse('$value');
  }
}
