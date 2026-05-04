import 'package:sqflite/sqflite.dart';

import '../models/data_import_result.dart';
import '../models/product.dart';
import '../models/product_unit_price.dart';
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
      final product = await _attachUnitPrices(db, Product.fromMap(row));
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
    required List<ProductUnitPrice> unitPrices,
  }) async {
    final normalizedBarcode = Product.normalizeBarcode(barcode);
    final normalizedUnits = _normalizeUnitPrices(unitPrices);
    _validateProductInput(normalizedBarcode, name, normalizedUnits);

    final now = DateTime.now();
    final db = await _appDatabase.database;
    final existing = await _findLatestProductByBarcode(db, normalizedBarcode);

    if (existing != null) {
      return updateProduct(
        id: existing.id!,
        barcode: normalizedBarcode,
        name: name,
        unitPrices: normalizedUnits,
      );
    }

    final product = Product(
      barcode: normalizedBarcode,
      name: name.trim(),
      unitPrices: normalizedUnits,
      createdAt: now,
      updatedAt: now,
    );

    return db.transaction((txn) async {
      final id = await txn.insert('products', product.toMap());
      await _replaceUnitPrices(txn, id, normalizedUnits, now);
      return product.copyWith(id: id);
    });
  }

  Future<Product> updateProduct({
    required int id,
    required String barcode,
    required String name,
    required List<ProductUnitPrice> unitPrices,
  }) async {
    final normalizedBarcode = Product.normalizeBarcode(barcode);
    final normalizedUnits = _normalizeUnitPrices(unitPrices);
    _validateProductInput(normalizedBarcode, name, normalizedUnits);

    final db = await _appDatabase.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'products',
        where: 'id = ?',
        whereArgs: <Object?>[id],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw StateError('San pham khong ton tai');
      }

      final now = DateTime.now();
      final current = Product.fromMap(rows.first);
      final updated = current.copyWith(
        barcode: normalizedBarcode,
        name: name.trim(),
        unitPrices: normalizedUnits,
        updatedAt: now,
        isActive: true,
      );

      await txn.update(
        'products',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await _replaceUnitPrices(txn, id, normalizedUnits, now);
      return updated;
    });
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
      final normalizedUnits = _normalizeUnitPrices(product.unitPrices);
      final normalized = product.copyWith(
        barcode: Product.normalizeBarcode(product.barcode),
        name: product.name.trim(),
        unitPrices: normalizedUnits,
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
          final id = await txn.insert('products', incoming.toMap());
          await _replaceUnitPrices(
            txn,
            id,
            incoming.unitPrices,
            DateTime.now(),
          );
          added++;
          continue;
        }

        if (_incomingWins(incoming, local, false)) {
          final id = await txn.insert('products', incoming.toMap());
          await _replaceUnitPrices(
            txn,
            id,
            incoming.unitPrices,
            DateTime.now(),
          );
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
    return _attachUnitPrices(executor, Product.fromMap(rows.first));
  }

  Future<Product> _attachUnitPrices(
    DatabaseExecutor executor,
    Product product,
  ) async {
    final productId = product.id;
    if (productId == null) {
      return product;
    }

    final rows = await executor.query(
      'product_unit_prices',
      where: 'product_id = ?',
      whereArgs: <Object?>[productId],
      orderBy: 'sort_order ASC, id ASC',
    );

    if (rows.isEmpty) {
      return product;
    }

    return product.copyWith(
      unitPrices: rows.map(ProductUnitPrice.fromMap).toList(),
    );
  }

  Future<void> _replaceUnitPrices(
    DatabaseExecutor executor,
    int productId,
    List<ProductUnitPrice> unitPrices,
    DateTime timestamp,
  ) async {
    await executor.delete(
      'product_unit_prices',
      where: 'product_id = ?',
      whereArgs: <Object?>[productId],
    );

    for (var index = 0; index < unitPrices.length; index++) {
      final unit = unitPrices[index].copyWith(sortOrder: index);
      final map = unit.toMap(productId)
        ..['created_at'] = timestamp.toIso8601String()
        ..['updated_at'] = timestamp.toIso8601String();
      await executor.insert('product_unit_prices', map);
    }
  }

  List<ProductUnitPrice> _normalizeUnitPrices(
    List<ProductUnitPrice> unitPrices,
  ) {
    final normalized = <ProductUnitPrice>[];
    final seen = <String>{};

    for (final unit in unitPrices) {
      final unitName = unit.unitName.trim();
      if (unitName.isEmpty || unit.price < 0) {
        continue;
      }

      final key = unitName.toLowerCase();
      if (seen.contains(key)) {
        continue;
      }

      seen.add(key);
      normalized.add(
        ProductUnitPrice(
          unitName: unitName,
          price: unit.price,
          sortOrder: normalized.length,
        ),
      );
    }

    return normalized;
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
        product.unitPrices.isNotEmpty &&
        product.unitPrices.every((unit) {
          return unit.unitName.trim().isNotEmpty && unit.price >= 0;
        });
  }

  void _validateProductInput(
    String barcode,
    String name,
    List<ProductUnitPrice> unitPrices,
  ) {
    if (barcode.isEmpty) {
      throw ArgumentError('Ma vach khong duoc rong');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError('Ten san pham khong duoc rong');
    }
    if (unitPrices.isEmpty) {
      throw ArgumentError('Can it nhat mot don vi gia');
    }
  }
}
