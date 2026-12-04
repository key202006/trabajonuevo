/// Modelo de la tabla `productos`.
class Producto {
  final int? id;
  final String nombre;
  final double precio;
  final int stock;
  final int proveedorId;

  /// Viene del INNER JOIN con `proveedores` (no es una columna de la tabla).
  final String? proveedorNombre;

  const Producto({
    this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.proveedorId,
    this.proveedorNombre,
  });

  /// Se considera stock bajo cuando quedan 5 unidades o menos.
  static const int umbralStockBajo = 5;

  bool get stockBajo => stock <= umbralStockBajo;

  factory Producto.fromMap(Map<String, Object?> map) {
    return Producto(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      precio: (map['precio'] as num).toDouble(),
      stock: map['stock'] as int,
      proveedorId: map['proveedor_id'] as int,
      proveedorNombre: map['proveedor_nombre'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'proveedor_id': proveedorId,
    };
  }
}
