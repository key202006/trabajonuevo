import 'package:flutter/material.dart';

import '../presentation/screen/principal_screen.dart';
import '../presentation/screen/producto_form_screen.dart';
import '../presentation/screen/productos_screen.dart';
import '../presentation/screen/proveedor_form_screen.dart';
import '../presentation/screen/proveedores_screen.dart';

class Rutas {
  static const principal = '/';
  static const productos = '/productos';
  static const productoForm = '/productos/form';
  static const proveedores = '/proveedores';
  static const proveedorForm = '/proveedores/form';

  static Map<String, WidgetBuilder> get routes => {
        principal: (context) => const Principal(),
        productos: (context) => const ProductosScreen(),
        productoForm: (context) => const ProductoFormScreen(),
        proveedores: (context) => const ProveedoresScreen(),
        proveedorForm: (context) => const ProveedorFormScreen(),
      };
}
