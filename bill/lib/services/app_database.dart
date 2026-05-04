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
      version: 4,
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
  unit_name TEXT NOT NULL DEFAULT 'Đơn vị',
  unit_price INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  line_total INTEGER NOT NULL,
  FOREIGN KEY (sale_id) REFERENCES sales(id)
);
''');

        batch.execute(_createProductUnitPricesTableSql);
        batch.execute(_createPrinterSettingsTableSql);
        batch.execute(_createStoreSettingsTableSql);

        await batch.commit();
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(_createPrinterSettingsTableSql);
        }
        if (oldVersion < 3) {
          await db.execute(_createStoreSettingsTableSql);
        }
        if (oldVersion < 4) {
          await db.execute(_createProductUnitPricesTableSql);
          await _addColumnIfMissing(
            db,
            tableName: 'sale_items',
            columnName: 'unit_name',
            columnSql: "unit_name TEXT NOT NULL DEFAULT 'Đơn vị'",
          );
          await db.execute('''
INSERT INTO product_unit_prices (
  product_id,
  unit_name,
  price,
  sort_order,
  created_at,
  updated_at
)
SELECT
  id,
  'Đơn vị',
  price,
  0,
  created_at,
  updated_at
FROM products
WHERE id NOT IN (
  SELECT product_id FROM product_unit_prices
);
''');
        }
      },
    );
  }

  static Future<void> _addColumnIfMissing(
    Database db, {
    required String tableName,
    required String columnName,
    required String columnSql,
  }) async {
    final columns = await db.rawQuery('PRAGMA table_info($tableName)');
    final exists = columns.any((column) => column['name'] == columnName);
    if (!exists) {
      await db.execute('ALTER TABLE $tableName ADD COLUMN $columnSql');
    }
  }

  static const _createProductUnitPricesTableSql = '''
CREATE TABLE IF NOT EXISTS product_unit_prices (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  product_id INTEGER NOT NULL,
  unit_name TEXT NOT NULL,
  price INTEGER NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id)
);
''';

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

  static const _createStoreSettingsTableSql = '''
CREATE TABLE IF NOT EXISTS store_settings (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  shop_name TEXT NOT NULL DEFAULT '',
  updated_at TEXT NOT NULL
);
''';
}
