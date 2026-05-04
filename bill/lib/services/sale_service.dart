import '../models/cart_item.dart';
import 'app_database.dart';

class SaleService {
  SaleService(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> completeSale(List<CartItem> items) async {
    if (items.isEmpty) {
      throw ArgumentError('Don hang rong');
    }

    final totalAmount = items.fold<int>(
      0,
      (total, item) => total + item.lineTotal,
    );
    final db = await _appDatabase.database;

    return db.transaction((txn) async {
      final saleId = await txn.insert('sales', <String, Object?>{
        'total_amount': totalAmount,
        'created_at': DateTime.now().toIso8601String(),
      });

      for (final item in items) {
        await txn.insert('sale_items', item.toSaleItemMap(saleId));
      }

      return saleId;
    });
  }
}
