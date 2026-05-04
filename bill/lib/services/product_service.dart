import 'package:sqflite/sqflite.dart';

import '../models/data_import_result.dart';
import '../models/product.dart';
import 'app_database.dart';

class ProductService {
  ProductService(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<Product>> getCurrentProducts({String keyword = ''}) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'products',
      where: 'is_active = 1',
      orderBy: 'barcode ASC, created_at DESC, updated_at DESC, id DESC',
    );

    final byBarcode = <String, Product>{};
    for (final row in rows) {
      final product = Product.fromMap(row);
      byBarcode.putIfAbsent(product.barcode, () => product);
    }

    final normalizedKeyword = keyword.trim().toLowerCase();
    final products = byBarcode.values.where((product) {
      if (normalizedKeyword.isEmpty) {
        return true;
      }
      return product.name.toLowerCase().contains(normalizedKeyword) ||
          product.barcode.toLowerCase().contains(normalizedKeyword);
    }).toList();

    products.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return products;
  }

  Future<Product?> findLatestProductByBarcode(String barcode) async {
    final db = await _appDatabase.database;
    return _findLatestProductByBarcode(db, barcode);
  }

  Future<Product> createProduct({
    required String barcode,
    required String name,
    required int price,
  }) async {
    final normalizedBarcode = Product.normalizeBarcode(barcode);
    _validateProductInput(normalizedBarcode, name, price);

    final now = DateTime.now();
    final db = await _appDatabase.database;
    final existing = await _findLatestProductByBarcode(db, normalizedBarcode);

    if (existing != null) {
      return updateProduct(
        id: existing.id!,
        barcode: normalizedBarcode,
        name: name,
        price: price,
      );
    }

    final product = Product(
      barcode: normalizedBarcode,
      name: name.trim(),
      price: price,
      createdAt: now,
      updatedAt: now,
    );
    final id = await db.insert('products', product.toMap());
    return product.copyWith(id: id);
  }

  Future<Product> updateProduct({
    required int id,
    required String barcode,
    required String name,
    required int price,
  }) async {
    final normalizedBarcode = Product.normalizeBarcode(barcode);
    _validateProductInput(normalizedBarcode, name, price);

    final db = await _appDatabase.database;
    final rows = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw StateError('San pham khong ton tai');
    }

    final current = Product.fromMap(rows.first);
    final updated = current.copyWith(
      barcode: normalizedBarcode,
      name: name.trim(),
      price: price,
      updatedAt: DateTime.now(),
      isActive: true,
    );

    await db.update(
      'products',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    return updated;
  }

  Future<void> deleteProduct(int id) async {
    final db = await _appDatabase.database;
    await db.update(
      'products',
      <String, Object?>{
        'is_active': 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<DataImportResult> mergeProducts(
    List<Product> importedProducts, {
    int invalidCount = 0,
  }) async {
    final db = await _appDatabase.database;
    final latestImportedByBarcode = <String, Product>{};

    for (final product in importedProducts) {
      final normalized = product.copyWith(
        barcode: Product.normalizeBarcode(product.barcode),
        name: product.name.trim(),
        isActive: true,
      );

      if (!_isValidImportedProduct(normalized)) {
        invalidCount++;
        continue;
      }

      final current = latestImportedByBarcode[normalized.barcode];
      if (current == null || _incomingWins(normalized, current, true)) {
        latestImportedByBarcode[normalized.barcode] = normalized;
      }
    }

    var added = 0;
    var updated = 0;
    var skipped = 0;

    await db.transaction((txn) async {
      for (final incoming in latestImportedByBarcode.values) {
        final local = await _findLatestProductByBarcode(txn, incoming.barcode);

        if (local == null) {
          await txn.insert('products', incoming.toMap());
          added++;
          continue;
        }

        if (_incomingWins(incoming, local, false)) {
          await txn.insert('products', incoming.toMap());
          updated++;
        } else {
          skipped++;
        }
      }
    });

    return DataImportResult(
      totalItems: importedProducts.length + invalidCount,
      added: added,
      updated: updated,
      skipped: skipped,
      invalid: invalidCount,
    );
  }

  Future<Product?> _findLatestProductByBarcode(
    DatabaseExecutor executor,
    String barcode,
  ) async {
    final normalizedBarcode = Product.normalizeBarcode(barcode);
    if (normalizedBarcode.isEmpty) {
      return null;
    }

    final rows = await executor.query(
      'products',
      where: 'barcode = ? AND is_active = 1',
      whereArgs: <Object?>[normalizedBarcode],
      orderBy: 'created_at DESC, updated_at DESC, id DESC',
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }
    return Product.fromMap(rows.first);
  }

  bool _incomingWins(Product incoming, Product current, bool allowEqual) {
    final createdComparison = incoming.createdAt.compareTo(current.createdAt);
    if (createdComparison != 0) {
      return createdComparison > 0;
    }

    final updatedComparison = incoming.updatedAt.compareTo(current.updatedAt);
    if (updatedComparison != 0) {
      return updatedComparison > 0;
    }

    return allowEqual;
  }

  bool _isValidImportedProduct(Product product) {
    return product.barcode.isNotEmpty &&
        product.name.trim().isNotEmpty &&
        product.price >= 0;
  }

  void _validateProductInput(String barcode, String name, int price) {
    if (barcode.isEmpty) {
      throw ArgumentError('Ma vach khong duoc rong');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError('Ten san pham khong duoc rong');
    }
    if (price < 0) {
      throw ArgumentError('Gia san pham khong hop le');
    }
  }
}
