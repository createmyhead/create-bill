class Product {
  const Product({
    this.id,
    required this.barcode,
    required this.name,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  final int? id;
  final String barcode;
  final String name;
  final int price;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  static String normalizeBarcode(String value) => value.trim();

  Product copyWith({
    int? id,
    String? barcode,
    String? name,
    int? price,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map['id'] as int?,
      barcode: map['barcode'] as String,
      name: map['name'] as String,
      price: map['price'] as int,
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
    final price = _parsePrice(json['price']);
    final createdAt = _parseDate(json['createdAt'] ?? json['created_at']);
    final updatedAt = _parseDate(
      json['updatedAt'] ?? json['updated_at'] ?? json['createdAt'],
    );

    if (barcode.isEmpty) {
      throw const FormatException('Ma vach khong hop le');
    }
    if (name.isEmpty) {
      throw const FormatException('Ten san pham khong hop le');
    }
    if (price < 0) {
      throw const FormatException('Gia san pham khong hop le');
    }

    return Product(
      barcode: barcode,
      name: name,
      price: price,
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
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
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

  static DateTime _parseDate(Object? value) {
    if (value == null) {
      throw const FormatException('Thoi gian khong hop le');
    }
    return DateTime.parse('$value');
  }
}
