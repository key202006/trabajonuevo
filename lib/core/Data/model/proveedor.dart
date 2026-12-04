/// Modelo de la tabla `proveedores`.
class Proveedor {
  final int? id;
  final String nombre;
  final String telefono;
  final String correo;

  /// Solo se llena en consultas que cuentan los productos del proveedor.
  final int totalProductos;

  const Proveedor({
    this.id,
    required this.nombre,
    this.telefono = '',
    this.correo = '',
    this.totalProductos = 0,
  });

  factory Proveedor.fromMap(Map<String, Object?> map) {
    return Proveedor(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      telefono: (map['telefono'] as String?) ?? '',
      correo: (map['correo'] as String?) ?? '',
      totalProductos: (map['total_productos'] as int?) ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'nombre': nombre,
      'telefono': telefono,
      'correo': correo,
    };
  }
}
