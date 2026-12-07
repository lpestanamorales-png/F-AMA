import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ferreteria.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tabla de productos
        await db.execute('''
          CREATE TABLE productos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            codigo TEXT UNIQUE,
            nombre TEXT NOT NULL,
            categoria TEXT,
            unidad TEXT DEFAULT 'unidad',
            precio_compra REAL DEFAULT 0,
            precio_venta REAL NOT NULL,
            stock REAL DEFAULT 0,
            stock_minimo REAL DEFAULT 0,
            activo INTEGER DEFAULT 1,
            creado_en TEXT DEFAULT (datetime('now'))
          )
        ''');

        // Tabla de ventas
        await db.execute('''
          CREATE TABLE ventas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fecha TEXT DEFAULT (datetime('now')),
            total REAL NOT NULL,
            metodo_pago TEXT DEFAULT 'efectivo',
            nota TEXT
          )
        ''');

        // Tabla de detalles de venta
        await db.execute('''
          CREATE TABLE venta_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            venta_id INTEGER NOT NULL REFERENCES ventas(id) ON DELETE CASCADE,
            producto_id INTEGER NOT NULL REFERENCES productos(id),
            cantidad REAL NOT NULL,
            precio_unitario REAL NOT NULL,
            subtotal REAL NOT NULL
          )
        ''');

        // Tabla de movimientos
        await db.execute('''
          CREATE TABLE movimientos_stock (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            producto_id INTEGER NOT NULL REFERENCES productos(id),
            tipo TEXT NOT NULL,
            cantidad REAL NOT NULL,
            fecha TEXT DEFAULT (datetime('now')),
            referencia_id INTEGER
          )
        ''');

        await db.execute('CREATE INDEX idx_productos_nombre ON productos(nombre)');
      },
    );
  }

  // Método para insertar un producto nuevo
  Future<int> insertarProducto(Map<String, dynamic> producto) async {
    final db = await database;
    return await db.insert('productos', producto);
  }
}
