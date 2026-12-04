import 'package:flutter/material.dart';

import '../../core/Data/model/resumen.dart';
import '../../core/services/producto_service.dart';
import '../../core/theme/app_theme.dart';
import '../../routes/rutas.dart';
import '../widgets/contenido_centrado.dart';
import '../widgets/tarjeta_resumen.dart';

/// Dashboard: identidad de la app, indicadores y accesos a las secciones.
class Principal extends StatefulWidget {
  const Principal({super.key});

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  late Future<ResumenInventario> _resumen;

  @override
  void initState() {
    super.initState();
    _resumen = ProductoService.resumen();
  }

  void _recargar() {
    setState(() {
      _resumen = ProductoService.resumen();
    });
  }

  Future<void> _abrir(String ruta) async {
    await Navigator.pushNamed(context, ruta);
    if (mounted) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _recargar(),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              ContenidoCentrado(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Encabezado(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                      child: Text(
                        'Resumen',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: FutureBuilder<ResumenInventario>(
                        future: _resumen,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Text(
                              'No se pudo cargar el resumen: ${snapshot.error}',
                            );
                          }
                          if (!snapshot.hasData) {
                            return const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return _Indicadores(resumen: snapshot.data!);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Secciones',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _Acceso(
                            icono: Icons.inventory_2,
                            titulo: 'Productos',
                            subtitulo: 'Consultar, registrar y editar productos',
                            color: AppTheme.primario,
                            onTap: () => _abrir(Rutas.productos),
                          ),
                          const SizedBox(height: 12),
                          _Acceso(
                            icono: Icons.local_shipping,
                            titulo: 'Proveedores',
                            subtitulo: 'Administrar los datos de contacto',
                            color: Colors.orange.shade700,
                            onTap: () => _abrir(Rutas.proveedores),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primario, AppTheme.primarioOscuro],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.warehouse, color: Colors.white, size: 38),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inventario Fácil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Controla tus productos y proveedores',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Indicadores extends StatelessWidget {
  final ResumenInventario resumen;

  const _Indicadores({required this.resumen});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const espacio = 12.0;
        final columnas = constraints.maxWidth >= 600 ? 4 : 2;
        final ancho = (constraints.maxWidth - espacio * (columnas - 1)) / columnas;

        Widget tarjeta(IconData icono, String valor, String etiqueta, Color c) {
          return SizedBox(
            width: ancho,
            child: TarjetaResumen(
              icono: icono,
              valor: valor,
              etiqueta: etiqueta,
              color: c,
            ),
          );
        }

        return Wrap(
          spacing: espacio,
          runSpacing: espacio,
          children: [
            tarjeta(Icons.inventory_2, '${resumen.totalProductos}', 'Productos',
                AppTheme.primario),
            tarjeta(Icons.local_shipping, '${resumen.totalProveedores}',
                'Proveedores', Colors.orange.shade700),
            tarjeta(Icons.warning_amber_rounded, '${resumen.stockBajo}',
                'Stock bajo', AppTheme.peligro),
            tarjeta(Icons.payments,
                '\$${resumen.valorInventario.toStringAsFixed(2)}',
                'Valor inventario', Colors.indigo),
          ],
        );
      },
    );
  }
}

class _Acceso extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final Color color;
  final VoidCallback onTap;

  const _Acceso({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icono, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitulo,
                        style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
