# Inventario Fácil

Aplicación móvil de inventario hecha con **Flutter + SQLite (sqflite)**.
Permite gestionar **productos** y **proveedores** con una base de datos local
(los datos se conservan al cerrar la app o reiniciar el dispositivo).

## Cómo ejecutarla

```bash
flutter pub get
flutter run          # con un emulador Android o un celular conectado
```

> `sqflite` funciona en Android e iOS. No ejecutar en Windows/Linux/Web sin configuración extra.

## Estructura del proyecto

```
lib/
├── main.dart                         # MaterialApp, tema y rutas
├── routes/rutas.dart                 # Rutas nombradas (Navigator)
├── core/
│   ├── Data/model/                   # Modelos
│   │   ├── proveedor.dart
│   │   ├── producto.dart
│   │   └── resumen.dart              # Indicadores del dashboard
│   ├── services/                     # Acceso a SQLite (async/await)
│   │   ├── helper.dart               # Crea la BD, tablas y activa FK
│   │   ├── proveedor_service.dart    # CRUD proveedores
│   │   └── producto_service.dart     # CRUD productos + INNER JOIN + resumen
│   └── theme/app_theme.dart          # Paleta de colores y estilos
└── presentation/
    ├── screen/
    │   ├── principal_screen.dart         # Dashboard
    │   ├── productos_screen.dart         # Listado + búsqueda
    │   ├── producto_form_screen.dart     # Registrar / editar producto
    │   ├── proveedores_screen.dart       # Listado de proveedores
    │   └── proveedor_form_screen.dart    # Registrar / editar proveedor
    └── widgets/                      # Componentes reutilizables
        ├── tarjeta_resumen.dart, tarjeta_producto.dart, tarjeta_proveedor.dart
        ├── estado_vacio.dart, mensajes.dart, contenido_centrado.dart
```

## Base de datos

```sql
CREATE TABLE proveedores(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  telefono TEXT,
  correo TEXT
);

CREATE TABLE productos(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  precio REAL NOT NULL,
  stock INTEGER NOT NULL,
  proveedor_id INTEGER NOT NULL,
  FOREIGN KEY (proveedor_id) REFERENCES proveedores(id) ON DELETE RESTRICT
);
```

**Relación 1:N:** un proveedor suministra muchos productos; cada producto
pertenece a un solo proveedor (`productos.proveedor_id` → `proveedores.id`).

**Claves foráneas activas:** en `helper.dart`, dentro de `onConfigure`, se ejecuta
`PRAGMA foreign_keys = ON` (SQLite las trae desactivadas por defecto).
Con `ON DELETE RESTRICT` la base de datos rechaza borrar un proveedor que
tenga productos, y además la app lo valida antes (`contarProductos`) para
mostrar un mensaje claro y no dejar registros huérfanos.

**Consulta que relaciona productos con proveedores (INNER JOIN):**

```sql
SELECT p.id, p.nombre, p.precio, p.stock, p.proveedor_id,
       pr.nombre AS proveedor_nombre
FROM productos p
INNER JOIN proveedores pr ON pr.id = p.proveedor_id
WHERE p.nombre LIKE ?
ORDER BY p.nombre COLLATE NOCASE
```

## Requisitos cubiertos

| Requisito | Dónde |
|---|---|
| Crear BD y tablas desde la app | `core/services/helper.dart` |
| CRUD completo de productos y proveedores | `producto_service.dart`, `proveedor_service.dart` |
| Producto asociado a proveedor existente (Dropdown) | `producto_form_screen.dart` |
| Listado con nombre del proveedor (INNER JOIN) | `ProductoService.listar()` |
| Eliminar respetando integridad referencial | `proveedores_screen.dart` + `ON DELETE RESTRICT` |
| Validaciones (obligatorios, numéricos, nombre/correo) | formularios (`validator`) |
| Persistencia de datos | SQLite local |
| Estados vacíos, confirmaciones y errores | `estado_vacio.dart`, `mensajes.dart` |
| Dashboard con tarjetas de resumen y accesos | `principal_screen.dart` |
| Búsqueda por nombre | `productos_screen.dart` |
| `Future`/`async`/`await`, `FutureBuilder`, `setState` | servicios y pantallas |
| Navegación con rutas | `routes/rutas.dart` |
| Diseño adaptable | `ContenidoCentrado`, `LayoutBuilder` en el dashboard |

## Guion sugerido para el video de demostración

1. Abrir la app (dashboard vacío con estados en 0).
2. **Proveedores → +**: registrar 2 proveedores (probar validación de correo inválido).
3. **Productos → +**: registrar 3 productos eligiendo proveedor en el Dropdown.
4. Mostrar el listado (nombre, precio, stock, proveedor) y usar la búsqueda.
5. Editar un producto y un proveedor.
6. Intentar eliminar un proveedor **con** productos → mensaje de bloqueo.
7. Eliminar un producto y luego un proveedor sin productos.
8. Cerrar y volver a abrir la app para mostrar que los datos persisten.
9. Volver al dashboard y mostrar los indicadores actualizados.
