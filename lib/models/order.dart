import 'package:cloud_firestore/cloud_firestore.dart';

import 'json_utils.dart';
import 'order_status.dart';

/// Datos capturados en el formulario de "Nuevo pedido".
class OrderDraft {
  const OrderDraft({
    required this.client,
    required this.phone,
    required this.description,
    required this.price,
  });

  final String client;
  final String phone;
  final String description;
  final double price;
}

class WorkOrder {
  const WorkOrder({
    required this.id,
    required this.client,
    required this.phone,
    required this.description,
    required this.price,
    required this.status,
    required this.designerUid,
    required this.designerName,
    required this.createdBy,
    this.createdAt,
  });

  final String id;
  final String client;
  final String phone;
  final String description;
  final double price;
  final OrderStatus status;
  final String designerUid;
  final String designerName;
  final String createdBy;
  final DateTime? createdAt;

  bool isDesignedBy(String uid) => designerUid == uid;

  factory WorkOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return WorkOrder(
      id: doc.id,
      client: readString(d['client'], 'Cliente'),
      phone: readString(d['phone']),
      description: readString(d['description']),
      price: readDouble(d['price']),
      status: OrderStatus.fromLabel(d['status'] as String?),
      designerUid: readString(d['designerUid']),
      designerName: readString(d['designerName']),
      createdBy: readString(d['createdBy']),
      createdAt: readDate(d['createdAt']),
    );
  }
}
