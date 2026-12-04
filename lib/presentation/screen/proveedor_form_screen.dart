import 'package:flutter/material.dart';

import '../../core/Data/model/proveedor.dart';
import '../../core/services/proveedor_service.dart';
import '../widgets/contenido_centrado.dart';
import '../widgets/mensajes.dart';

/// Formulario para registrar o editar un proveedor.
/// Si recibe un [Proveedor] como argumento de la ruta, entra en modo edición.
class ProveedorFormScreen extends StatefulWidget {
  const ProveedorFormScreen({super.key});

  @override
  State<ProveedorFormScreen> createState() => _ProveedorFormScreenState();
}

class _ProveedorFormScreenState extends State<ProveedorFormScreen> {
  static final RegExp _formatoCorreo =
      RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');

  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  final _correo = TextEditingController();

  Proveedor? _proveedor;
  bool _inicializado = false;
  bool _guardando = false;

  bool get _esEdicion => _proveedor != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicializado) return;
    _inicializado = true;

    final argumento = ModalRoute.of(context)?.settings.arguments;
    if (argumento is Proveedor) {
      _proveedor = argumento;
      _nombre.text = argumento.nombre;
      _telefono.text = argumento.telefono;
      _correo.text = argumento.correo;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _correo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final proveedor = Proveedor(
      id: _proveedor?.id,
      nombre: _nombre.text.trim(),
      telefono: _telefono.text.trim(),
      correo: _correo.text.trim(),
    );

    try {
      if (_esEdicion) {
        await ProveedorService.actualizar(proveedor);
      } else {
        await ProveedorService.registrar(proveedor);
      }
      if (!mounted) return;
      Mensajes.exito(
        context,
        _esEdicion
            ? 'Proveedor actualizado correctamente'
            : 'Proveedor registrado correctamente',
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      Mensajes.error(context, 'No se pudo guardar el proveedor: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar proveedor' : 'Nuevo proveedor'),
      ),
      body: ContenidoCentrado(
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
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre o razón social',
                    prefixIcon: Icon(Icons.business),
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
                  controller: _telefono,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono (opcional)',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  validator: (valor) {
                    final texto = (valor ?? '').trim();
                    if (texto.isEmpty) return null;
                    final digitos = texto.replaceAll(RegExp(r'\D'), '');
                    if (digitos.length < 7 || digitos.length > 15) {
                      return 'Ingrese un teléfono válido (7 a 15 dígitos)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico (opcional)',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (valor) {
                    final texto = (valor ?? '').trim();
                    if (texto.isEmpty) return null;
                    if (!_formatoCorreo.hasMatch(texto)) {
                      return 'Ingrese un correo válido (ej. nombre@correo.com)';
                    }
                    return null;
                  },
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
      ),
    );
  }
}
