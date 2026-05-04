import 'package:sqflite/sqflite.dart';

import '../models/printer_settings.dart';
import 'app_database.dart';

class PrinterSettingsService {
  PrinterSettingsService(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<PrinterSettings> getSettings() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'printer_settings',
      where: 'id = ?',
      whereArgs: <Object?>[1],
      limit: 1,
    );

    if (rows.isEmpty) {
      return PrinterSettings.defaults();
    }

    return PrinterSettings.fromMap(rows.first);
  }

  Future<void> saveSettings(PrinterSettings settings) async {
    final db = await _appDatabase.database;
    await db.insert(
      'printer_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
