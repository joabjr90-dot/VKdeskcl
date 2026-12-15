import 'package:cloud_firestore/cloud_firestore.dart';

import 'json_utils.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  final String uid;
  final String name;
  final String email;
  final String role;

  String get roleLabel => switch (role) {
        'admin' => 'Administrador',
        _ => 'Empleado',
      };

  factory AppUser.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String fallbackName = 'Empleado',
    String fallbackEmail = '',
  }) {
    final d = doc.data() ?? const <String, dynamic>{};
    return AppUser(
      uid: doc.id,
      name: readString(d['name'], fallbackName),
      email: readString(d['email'], fallbackEmail),
      role: readString(d['role'], 'employee'),
    );
  }
}
