import 'package:flutter/material.dart';

import '../../core/Data/model/producto.dart';
import '../../core/services/producto_service.dart';
import '../../routes/rutas.dart';
import '../widgets/contenido_centrado.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/mensajes.dart';
import '../widgets/tarjeta_producto.dart';

/// Listado de productos con búsqueda por nombre.
class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  final TextEditingController _busqueda = TextEditingController();
  late Future<List<Producto>> _productos;

  @override
  void initState() {
    super.initState();
    _productos = ProductoService.listar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _recargar() {
    setState(() {
      _productos = ProductoService.listar(filtro: _busqueda.text);
    });
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    await Navigator.pushNamed(context, Rutas.productoForm, arguments: producto);
    if (mounted) _recargar();
  }

  Future<void> _eliminar(Producto producto) async {
    final confirmado = await Mensajes.confirmar(
      context,
      titulo: 'Eliminar producto',
      mensaje: '¿Seguro que desea eliminar "${producto.nombre}"?',
    );
    if (!confirmado || !mounted) return;

    try {
      await ProductoService.eliminar(producto.id!);
      if (!mounted) return;
      Mensajes.exito(context, 'Producto eliminado correctamente');
      _recargar();
    } catch (e) {
      if (!mounted) return;
      Mensajes.error(context, 'No se pudo eliminar el producto: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: ContenidoCentrado(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _busqueda,
                onChanged: (_) => _recargar(),
                decoration: InputDecoration(
                  hintText: 'Buscar producto por nombre',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _busqueda.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _busqueda.clear();
                            _recargar();
                          },
                        ),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Producto>>(
                future: _productos,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return EstadoVacio(
                      icono: Icons.error_outline,
                      titulo: 'Ocurrió un error',
                      mensaje: '${snapshot.error}',
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final productos = snapshot.data!;
                  if (productos.isEmpty) {
                    final buscando = _busqueda.text.trim().isNotEmpty;
                    return EstadoVacio(
                      icono: buscando ? Icons.search_off : Icons.inventory_2,
                      titulo: buscando
                          ? 'Sin resultados'
                          : 'Aún no hay productos',
                      mensaje: buscando
                          ? 'Ningún producto coincide con "${_busqueda.text}".'
                          : 'Toque el botón + para registrar su primer producto.',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: productos.length,
                    itemBuilder: (context, index) {
                      final producto = productos[index];
                      return TarjetaProducto(
                        producto: producto,
                        onEditar: () => _abrirFormulario(producto),
                        onEliminar: () => _eliminar(producto),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
    );
  }
}
