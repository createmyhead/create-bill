import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    final current = _database;
    if (current != null) {
      return current;
    }

    final opened = await _openDatabase();
    _database = opened;
    return opened;
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, 'bill_local.db'),
      version: 2,
      onCreate: (db, version) async {
        final batch = db.batch();

        batch.execute('''
CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  barcode TEXT NOT NULL,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
''');

        batch.execute('''
CREATE INDEX idx_products_barcode_created_at
ON products (barcode, created_at DESC);
''');

        batch.execute('''
CREATE TABLE sales (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  total_amount INTEGER NOT NULL,
  created_at TEXT NOT NULL
);
''');

        batch.execute('''
CREATE TABLE sale_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sale_id INTEGER NOT NULL,
  product_id INTEGER,
  barcode TEXT NOT NULL,
  name TEXT NOT NULL,
  unit_price INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  line_total INTEGER NOT NULL,
  FOREIGN KEY (sale_id) REFERENCES sales(id)
);
''');

        batch.execute(_createPrinterSettingsTableSql);

        await batch.commit();
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(_createPrinterSettingsTableSql);
        }
      },
    );
  }

  static const _createPrinterSettingsTableSql = '''
CREATE TABLE IF NOT EXISTS printer_settings (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  connection_type TEXT NOT NULL,
  wifi_ip TEXT NOT NULL DEFAULT '',
  wifi_port INTEGER NOT NULL DEFAULT 9100,
  bluetooth_name TEXT NOT NULL DEFAULT '',
  bluetooth_address TEXT NOT NULL DEFAULT '',
  paper_width_chars INTEGER NOT NULL DEFAULT 32,
  updated_at TEXT NOT NULL
);
''';
}
