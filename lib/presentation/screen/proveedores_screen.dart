import 'package:flutter/material.dart';

import '../../core/Data/model/proveedor.dart';
import '../../core/services/proveedor_service.dart';
import '../../routes/rutas.dart';
import '../widgets/contenido_centrado.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/mensajes.dart';
import '../widgets/tarjeta_proveedor.dart';

/// Listado de proveedores con sus datos de contacto.
class ProveedoresScreen extends StatefulWidget {
  const ProveedoresScreen({super.key});

  @override
  State<ProveedoresScreen> createState() => _ProveedoresScreenState();
}

class _ProveedoresScreenState extends State<ProveedoresScreen> {
  late Future<List<Proveedor>> _proveedores;

  @override
  void initState() {
    super.initState();
    _proveedores = ProveedorService.listar();
  }

  void _recargar() {
    setState(() {
      _proveedores = ProveedorService.listar();
    });
  }

  Future<void> _abrirFormulario([Proveedor? proveedor]) async {
    await Navigator.pushNamed(
      context,
      Rutas.proveedorForm,
      arguments: proveedor,
    );
    if (mounted) _recargar();
  }

  Future<void> _eliminar(Proveedor proveedor) async {
    // Regla de integridad: no se elimina un proveedor con productos asociados.
    final total = await ProveedorService.contarProductos(proveedor.id!);
    if (!mounted) return;

    if (total > 0) {
      await Mensajes.informar(
        context,
        titulo: 'No se puede eliminar',
        mensaje: 'El proveedor "${proveedor.nombre}" tiene $total '
            '${total == 1 ? 'producto asociado' : 'productos asociados'}. '
            'Elimine o reasigne esos productos antes de eliminarlo.',
      );
      return;
    }

    final confirmado = await Mensajes.confirmar(
      context,
      titulo: 'Eliminar proveedor',
      mensaje: '¿Seguro que desea eliminar a "${proveedor.nombre}"?',
    );
    if (!confirmado || !mounted) return;

    try {
      await ProveedorService.eliminar(proveedor.id!);
      if (!mounted) return;
      Mensajes.exito(context, 'Proveedor eliminado correctamente');
      _recargar();
    } catch (e) {
      if (!mounted) return;
      Mensajes.error(context, 'No se pudo eliminar el proveedor: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proveedores')),
      body: ContenidoCentrado(
        child: FutureBuilder<List<Proveedor>>(
          future: _proveedores,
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

            final proveedores = snapshot.data!;
            if (proveedores.isEmpty) {
              return const EstadoVacio(
                icono: Icons.local_shipping_outlined,
                titulo: 'Aún no hay proveedores',
                mensaje: 'Toque el botón + para registrar su primer proveedor.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.only(top: 10, bottom: 96),
              itemCount: proveedores.length,
              itemBuilder: (context, index) {
                final proveedor = proveedores[index];
                return TarjetaProveedor(
                  proveedor: proveedor,
                  onEditar: () => _abrirFormulario(proveedor),
                  onEliminar: () => _eliminar(proveedor),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor'),
      ),
    );
  }
}
