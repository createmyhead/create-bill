import 'package:sqflite/sqflite.dart';

import '../models/store_settings.dart';
import 'app_database.dart';

class StoreSettingsService {
  StoreSettingsService(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<StoreSettings> getSettings() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'store_settings',
      where: 'id = ?',
      whereArgs: <Object?>[1],
      limit: 1,
    );

    if (rows.isEmpty) {
      return StoreSettings.defaults();
    }

    return StoreSettings.fromMap(rows.first);
  }

  Future<void> saveShopName(String shopName) async {
    final db = await _appDatabase.database;
    await db.insert(
      'store_settings',
      StoreSettings(shopName: shopName).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
