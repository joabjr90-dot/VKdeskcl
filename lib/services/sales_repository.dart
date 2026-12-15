import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/sale.dart';

/// Acceso a la colección `sales`.
class SalesRepository {
  SalesRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('sales');

  Stream<List<Sale>> watch() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(Sale.fromDoc).toList());

  Future<void> create(
    SaleDraft draft, {
    required String uid,
    required String sellerName,
  }) async {
    await _col.add({
      'product': draft.product,
      'client': draft.client,
      'quantity': draft.quantity,
      'unitPrice': draft.unitPrice,
      'total': draft.total,
      'createdBy': uid,
      'sellerName': sellerName,
      'createdAt': FieldValue.serverTimestamp(),
      'year': DateTime.now().year,
    });
  }
}
