import 'package:flutter/material.dart';

/// Limita el ancho del contenido para que se vea bien en celulares,
/// tablets y pantallas anchas.
class ContenidoCentrado extends StatelessWidget {
  final Widget child;
  final double anchoMaximo;

  const ContenidoCentrado({
    super.key,
    required this.child,
    this.anchoMaximo = 800,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: child,
      ),
    );
  }
}
