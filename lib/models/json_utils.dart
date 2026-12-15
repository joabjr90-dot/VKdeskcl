import 'package:cloud_firestore/cloud_firestore.dart';

/// Lectores tolerantes: un documento incompleto nunca debe romper la pantalla.
String readString(Object? value, [String fallback = '']) {
  final text = value?.toString().trim();
  return (text == null || text.isEmpty) ? fallback : text;
}

double readDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

int readInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? readDate(Object? value) => value is Timestamp ? value.toDate() : null;
