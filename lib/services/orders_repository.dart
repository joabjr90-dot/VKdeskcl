import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors.dart';
import '../models/order.dart';
import '../models/order_status.dart';

/// Acceso a la colección `orders`. Cada transición de estado valida el
/// estado actual dentro de una transacción para evitar choques entre
/// dos personas que actúan a la vez.
class OrdersRepository {
  OrdersRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('orders');

  Stream<List<WorkOrder>> watch() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(WorkOrder.fromDoc).toList());

  Future<void> create(OrderDraft draft, {required String createdBy}) async {
    await _col.add({
      'client': draft.client,
      'phone': draft.phone,
      'description': draft.description,
      'price': draft.price,
      'status': OrderStatus.unassigned.label,
      'designerUid': '',
      'designerName': '',
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Un diseñador toma un pedido libre.
  Future<void> claim(String id, {required String uid, required String name}) {
    return _transition(
      id,
      check: (d) => d['status'] == OrderStatus.unassigned.label,
      error: 'Este pedido ya fue tomado por otra persona.',
      changes: {
        'status': OrderStatus.designing.label,
        'designerUid': uid,
        'designerName': name,
        'claimedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  /// El diseñador devuelve el pedido para que otra persona lo tome.
  Future<void> release(String id, {required String uid}) {
    return _transition(
      id,
      check: (d) =>
          d['status'] == OrderStatus.designing.label && d['designerUid'] == uid,
      error: 'Solo quien tiene el pedido puede soltarlo.',
      changes: {
        'status': OrderStatus.unassigned.label,
        'designerUid': '',
        'designerName': '',
      },
    );
  }

  Future<void> finishDesign(String id, {required String uid}) {
    return _transition(
      id,
      check: (d) =>
          d['status'] == OrderStatus.designing.label && d['designerUid'] == uid,
      error: 'Solo quien tiene el pedido puede terminarlo.',
      changes: {
        'status': OrderStatus.designed.label,
        'finishedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  Future<void> markDelivered(String id) {
    return _transition(
      id,
      check: (d) => d['status'] == OrderStatus.designed.label,
      error: 'El diseño debe estar terminado antes de entregarlo.',
      changes: {
        'status': OrderStatus.delivered.label,
        'deliveredAt': FieldValue.serverTimestamp(),
      },
    );
  }

  Future<void> _transition(
    String id, {
    required bool Function(Map<String, dynamic> data) check,
    required String error,
    required Map<String, Object?> changes,
  }) {
    final ref = _col.doc(id);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (!snap.exists || data == null || !check(data)) {
        throw AppException(error);
      }
      tx.update(ref, {...changes, 'updatedAt': FieldValue.serverTimestamp()});
    });
  }
}
