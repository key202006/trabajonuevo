import 'package:sqflite/sqflite.dart';

/// Abre (y crea la primera vez) la base de datos SQLite local.
class Helper {
  static Future<Database>? _database;

  static Future<Database> get database => _database ??= _abrir();

  static Future<Database> _abrir() async {
    final ruta = '${await getDatabasesPath()}/inventario.db';

    return openDatabase(
      ruta,
      version: 1,
      // SQLite trae las claves foráneas desactivadas: hay que activarlas
      // en cada conexión para que se respeten.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE proveedores(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            telefono TEXT,
            correo TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE productos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            precio REAL NOT NULL,
            stock INTEGER NOT NULL,
            proveedor_id INTEGER NOT NULL,
            FOREIGN KEY (proveedor_id)
              REFERENCES proveedores(id)
              ON DELETE RESTRICT
          )
        ''');
      },
    );
  }
}
