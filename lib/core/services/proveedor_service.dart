import '../Data/model/proveedor.dart';
import 'helper.dart';

class ProveedorService {
  static Future<int> registrar(Proveedor proveedor) async {
    final database = await Helper.database;
    return database.insert('proveedores', proveedor.toMap());
  }

  static Future<int> actualizar(Proveedor proveedor) async {
    final database = await Helper.database;
    return database.update(
      'proveedores',
      proveedor.toMap(),
      where: 'id = ?',
      whereArgs: [proveedor.id],
    );
  }

  /// Elimina el proveedor. Antes se debe validar con [contarProductos];
  /// además la clave foránea (ON DELETE RESTRICT) impide dejar huérfanos.
  static Future<int> eliminar(int id) async {
    final database = await Helper.database;
    return database.delete(
      'proveedores',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Lista los proveedores junto con la cantidad de productos que suministran.
  static Future<List<Proveedor>> listar() async {
    final database = await Helper.database;
    final rows = await database.rawQuery('''
      SELECT pr.id, pr.nombre, pr.telefono, pr.correo,
             (SELECT COUNT(*) FROM productos p WHERE p.proveedor_id = pr.id)
               AS total_productos
      FROM proveedores pr
      ORDER BY pr.nombre COLLATE NOCASE
    ''');
    return rows.map(Proveedor.fromMap).toList();
  }

  static Future<int> contarProductos(int proveedorId) async {
    final database = await Helper.database;
    final rows = await database.rawQuery(
      'SELECT COUNT(*) AS total FROM productos WHERE proveedor_id = ?',
      [proveedorId],
    );
    return rows.first['total'] as int;
  }
}
