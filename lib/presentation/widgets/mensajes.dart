import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Mensajes de confirmación, error y diálogos reutilizables.
class Mensajes {
  static void exito(BuildContext context, String texto) {
    _snack(context, texto, Colors.green.shade700, Icons.check_circle);
  }

  static void error(BuildContext context, String texto) {
    _snack(context, texto, AppTheme.peligro, Icons.error);
  }

  static void _snack(
    BuildContext context,
    String texto,
    Color color,
    IconData icono,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              Icon(icono, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(texto)),
            ],
          ),
        ),
      );
  }

  /// Pregunta si/no. Devuelve `true` solo si el usuario confirma.
  static Future<bool> confirmar(
    BuildContext context, {
    required String titulo,
    required String mensaje,
    String textoConfirmar = 'Eliminar',
  }) async {
    final respuesta = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded,
            color: AppTheme.acento, size: 40),
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.peligro,
              minimumSize: const Size(110, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(textoConfirmar),
          ),
        ],
      ),
    );
    return respuesta ?? false;
  }

  /// Diálogo informativo con un solo botón.
  static Future<void> informar(
    BuildContext context, {
    required String titulo,
    required String mensaje,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.block, color: AppTheme.peligro, size: 40),
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}
