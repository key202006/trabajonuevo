import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_333/core/Data/model/producto.dart';
import 'package:flutter_application_333/core/Data/model/proveedor.dart';

void main() {
  test('Proveedor se convierte a Map y de vuelta', () {
    const proveedor = Proveedor(
      id: 1,
      nombre: 'Distribuidora Norte',
      telefono: '3001234567',
      correo: 'norte@correo.com',
    );

    final copia = Proveedor.fromMap({'id': 1, ...proveedor.toMap()});

    expect(copia.nombre, 'Distribuidora Norte');
    expect(copia.telefono, '3001234567');
    expect(copia.correo, 'norte@correo.com');
  });

  test('Producto se convierte a Map y detecta stock bajo', () {
    const producto = Producto(
      id: 1,
      nombre: 'Arroz 500 g',
      precio: 2.5,
      stock: 3,
      proveedorId: 1,
    );

    final copia = Producto.fromMap({
      'id': 1,
      ...producto.toMap(),
      'proveedor_nombre': 'Distribuidora Norte',
    });

    expect(copia.precio, 2.5);
    expect(copia.proveedorNombre, 'Distribuidora Norte');
    expect(copia.stockBajo, isTrue);
  });
}
