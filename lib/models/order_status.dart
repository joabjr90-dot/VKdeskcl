/// Estados de un pedido. [label] es el texto que se guarda en Firestore,
/// así que NO lo cambies o los pedidos existentes dejarán de coincidir.
enum OrderStatus {
  unassigned('Sin diseñador'),
  designing('En diseño'),
  designed('Diseño terminado'),
  delivered('Entregado');

  const OrderStatus(this.label);
  final String label;

  static OrderStatus fromLabel(String? value) => OrderStatus.values.firstWhere(
        (s) => s.label == value,
        orElse: () => OrderStatus.unassigned,
      );
}
