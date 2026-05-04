import '../models/cart_item.dart';
import '../models/sale_receipt.dart';
import 'app_database.dart';

class SaleService {
  SaleService(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<SaleReceipt> completeSale(List<CartItem> items) async {
    if (items.isEmpty) {
      throw ArgumentError('Don hang rong');
    }

    final saleItems = List<CartItem>.unmodifiable(items);
    final totalAmount = items.fold<int>(
      0,
      (total, item) => total + item.lineTotal,
    );
    final createdAt = DateTime.now();
    final db = await _appDatabase.database;

    return db.transaction((txn) async {
      final saleId = await txn.insert('sales', <String, Object?>{
        'total_amount': totalAmount,
        'created_at': createdAt.toIso8601String(),
      });

      for (final item in saleItems) {
        await txn.insert('sale_items', item.toSaleItemMap(saleId));
      }

      return SaleReceipt(
        saleId: saleId,
        items: saleItems,
        totalAmount: totalAmount,
        createdAt: createdAt,
      );
    });
  }
}
