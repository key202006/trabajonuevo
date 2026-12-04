import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/Data/model/producto.dart';
import '../../core/Data/model/proveedor.dart';
import '../../core/services/producto_service.dart';
import '../../core/services/proveedor_service.dart';
import '../../routes/rutas.dart';
import '../widgets/contenido_centrado.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/mensajes.dart';

/// Formulario para registrar o editar un producto.
/// Si recibe un [Producto] como argumento de la ruta, entra en modo edición.
class ProductoFormScreen extends StatefulWidget {
  const ProductoFormScreen({super.key});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _precio = TextEditingController();
  final _stock = TextEditingController();

  late final Future<List<Proveedor>> _proveedores;
  Producto? _producto;
  int? _proveedorId;
  bool _inicializado = false;
  bool _guardando = false;

  bool get _esEdicion => _producto != null;

  @override
  void initState() {
    super.initState();
    _proveedores = ProveedorService.listar();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicializado) return;
    _inicializado = true;

    final argumento = ModalRoute.of(context)?.settings.arguments;
    if (argumento is Producto) {
      _producto = argumento;
      _nombre.text = argumento.nombre;
      _precio.text = argumento.precio.toString();
      _stock.text = argumento.stock.toString();
      _proveedorId = argumento.proveedorId;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _stock.dispose();
    super.dispose();
  }

  double? _leerPrecio(String? texto) {
    return double.tryParse((texto ?? '').trim().replaceAll(',', '.'));
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final producto = Producto(
      id: _producto?.id,
      nombre: _nombre.text.trim(),
      precio: _leerPrecio(_precio.text)!,
      stock: int.parse(_stock.text.trim()),
      proveedorId: _proveedorId!,
    );

    try {
      if (_esEdicion) {
        await ProductoService.actualizar(producto);
      } else {
        await ProductoService.registrar(producto);
      }
      if (!mounted) return;
      Mensajes.exito(
        context,
        _esEdicion
            ? 'Producto actualizado correctamente'
            : 'Producto registrado correctamente',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      Mensajes.error(context, 'No se pudo guardar el producto: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: FutureBuilder<List<Proveedor>>(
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
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const EstadoVacio(
                  icono: Icons.local_shipping_outlined,
                  titulo: 'Primero registre un proveedor',
                  mensaje:
                      'Cada producto debe estar asociado a un proveedor existente.',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: FilledButton.icon(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, Rutas.proveedorForm),
                    icon: const Icon(Icons.add),
                    label: const Text('Registrar proveedor'),
                  ),
                ),
              ],
            );
          }

          return ContenidoCentrado(
            anchoMaximo: 600,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nombre,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del producto',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'El nombre es obligatorio';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _precio,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Precio unitario',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'El precio es obligatorio';
                        }
                        final precio = _leerPrecio(valor);
                        if (precio == null) return 'Ingrese un número válido';
                        if (precio < 0) return 'El precio no puede ser negativo';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _stock,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Stock disponible',
                        prefixIcon: Icon(Icons.layers_outlined),
                      ),
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'El stock es obligatorio';
                        }
                        if (int.tryParse(valor.trim()) == null) {
                          return 'Ingrese un número entero válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _proveedorId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Proveedor',
                        prefixIcon: Icon(Icons.local_shipping_outlined),
                      ),
                      items: [
                        for (final proveedor in proveedores)
                          DropdownMenuItem<int>(
                            value: proveedor.id,
                            child: Text(
                              proveedor.nombre,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (valor) => _proveedorId = valor,
                      validator: (valor) =>
                          valor == null ? 'Seleccione un proveedor' : null,
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: _guardando ? null : _guardar,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(_esEdicion ? 'Guardar cambios' : 'Registrar'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
