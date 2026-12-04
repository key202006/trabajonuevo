/// Indicadores que se muestran en el dashboard.
class ResumenInventario {
  final int totalProductos;
  final int totalProveedores;
  final int stockBajo;
  final double valorInventario;

  const ResumenInventario({
    required this.totalProductos,
    required this.totalProveedores,
    required this.stockBajo,
    required this.valorInventario,
  });
}
