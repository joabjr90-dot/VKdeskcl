import 'package:cloud_firestore/cloud_firestore.dart';

import 'json_utils.dart';

/// Datos capturados en el formulario de "Registrar venta".
class SaleDraft {
  const SaleDraft({
    required this.product,
    required this.client,
    required this.quantity,
    required this.unitPrice,
  });

  final String product;
  final String client;
  final int quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;
}

class Sale {
  const Sale({
    required this.id,
    required this.product,
    required this.client,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    required this.sellerName,
    this.createdAt,
  });

  final String id;
  final String product;
  final String client;
  final int quantity;
  final double unitPrice;
  final double total;
  final String sellerName;
  final DateTime? createdAt;

  factory Sale.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return Sale(
      id: doc.id,
      product: readString(d['product'], 'Sin nombre'),
      client: readString(d['client']),
      quantity: readInt(d['quantity']),
      unitPrice: readDouble(d['unitPrice']),
      total: readDouble(d['total']),
      sellerName: readString(d['sellerName']),
      createdAt: readDate(d['createdAt']),
    );
  }
}
