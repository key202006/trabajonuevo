import '../Data/model/producto.dart';
import '../Data/model/resumen.dart';
import 'helper.dart';

class ProductoService {
  static Future<int> registrar(Producto producto) async {
    final database = await Helper.database;
    return database.insert('productos', producto.toMap());
  }

  static Future<int> actualizar(Producto producto) async {
    final database = await Helper.database;
    return database.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  static Future<int> eliminar(int id) async {
    final database = await Helper.database;
    return database.delete(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Lista los productos con el nombre de su proveedor (INNER JOIN).
  /// [filtro] busca por nombre del producto.
  static Future<List<Producto>> listar({String filtro = ''}) async {
    final database = await Helper.database;
    final rows = await database.rawQuery(
      '''
      SELECT p.id, p.nombre, p.precio, p.stock, p.proveedor_id,
             pr.nombre AS proveedor_nombre
      FROM productos p
      INNER JOIN proveedores pr ON pr.id = p.proveedor_id
      WHERE p.nombre LIKE ?
      ORDER BY p.nombre COLLATE NOCASE
      ''',
      ['%${filtro.trim()}%'],
    );
    return rows.map(Producto.fromMap).toList();
  }

  /// Indicadores del dashboard.
  static Future<ResumenInventario> resumen() async {
    final database = await Helper.database;
    final rows = await database.rawQuery('''
      SELECT
        (SELECT COUNT(*) FROM productos) AS total_productos,
        (SELECT COUNT(*) FROM proveedores) AS total_proveedores,
        (SELECT COUNT(*) FROM productos
           WHERE stock <= ${Producto.umbralStockBajo}) AS stock_bajo,
        (SELECT COALESCE(SUM(precio * stock), 0) FROM productos)
           AS valor_inventario
    ''');
    final fila = rows.first;
    return ResumenInventario(
      totalProductos: fila['total_productos'] as int,
      totalProveedores: fila['total_proveedores'] as int,
      stockBajo: fila['stock_bajo'] as int,
      valorInventario: (fila['valor_inventario'] as num).toDouble(),
    );
  }
}
