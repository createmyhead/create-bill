class StoreSettings {
  const StoreSettings({required this.shopName});

  factory StoreSettings.defaults() {
    return const StoreSettings(shopName: '');
  }

  final String shopName;

  String get displayTitle {
    final normalizedName = shopName.trim();
    if (normalizedName.isEmpty) {
      return 'Tạp Hóa';
    }
    return 'Tạp Hóa $normalizedName';
  }

  factory StoreSettings.fromMap(Map<String, Object?> map) {
    return StoreSettings(shopName: map['shop_name'] as String? ?? '');
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': 1,
      'shop_name': shopName.trim(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
