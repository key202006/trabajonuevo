import 'package:flutter/material.dart';

import '../../core/Data/model/proveedor.dart';
import '../../core/theme/app_theme.dart';

/// Tarjeta de un proveedor en el listado.
class TarjetaProveedor extends StatelessWidget {
  final Proveedor proveedor;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const TarjetaProveedor({
    super.key,
    required this.proveedor,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.acento.withValues(alpha: 0.2),
              child: Text(
                proveedor.nombre.isEmpty
                    ? '?'
                    : proveedor.nombre[0].toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppTheme.primarioOscuro,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    proveedor.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (proveedor.telefono.isNotEmpty)
                    _Dato(icono: Icons.phone, texto: proveedor.telefono),
                  if (proveedor.correo.isNotEmpty)
                    _Dato(icono: Icons.email_outlined, texto: proveedor.correo),
                  const SizedBox(height: 6),
                  Text(
                    proveedor.totalProductos == 1
                        ? '1 producto'
                        : '${proveedor.totalProductos} productos',
                    style: const TextStyle(
                      color: AppTheme.primario,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: 'Editar',
                  onPressed: onEditar,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  onPressed: onEliminar,
                  icon: const Icon(Icons.delete_outline,
                      color: AppTheme.peligro),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Dato({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Icon(icono, size: 14, color: Colors.grey.shade600),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }
}
