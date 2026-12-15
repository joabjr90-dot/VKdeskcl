import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Error de negocio con un mensaje listo para mostrar a la persona usuaria.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

String authErrorMessage(String code) => switch (code) {
      'email-already-in-use' => 'Ese correo ya está registrado.',
      'invalid-email' => 'El correo no es válido.',
      'weak-password' => 'La contraseña debe tener al menos 6 caracteres.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Correo o contraseña incorrectos.',
      'user-disabled' => 'Esta cuenta fue deshabilitada.',
      'too-many-requests' =>
        'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.',
      'network-request-failed' => 'Revisa tu conexión a internet.',
      'operation-not-allowed' =>
        'Activa este método de acceso en Firebase Authentication.',
      _ => 'Error de acceso ($code).',
    };

/// Convierte cualquier excepción en un texto entendible.
String friendlyError(Object error) {
  if (error is AppException) return error.message;
  if (error is FirebaseAuthException) return authErrorMessage(error.code);
  if (error is FirebaseException) {
    return switch (error.code) {
      'permission-denied' =>
        'No tienes permiso para hacer esto. Revisa las reglas de Firestore.',
      'unavailable' || 'deadline-exceeded' =>
        'No hay conexión con el servidor. Inténtalo de nuevo.',
      'not-found' => 'No se encontró el registro.',
      _ => 'Error de Firebase (${error.code}).',
    };
  }
  return 'Ocurrió un error inesperado: $error';
}
