import 'package:firebase_core/firebase_core.dart';

/// Configuración Android del proyecto Firebase vkdeskapp.
/// No contiene credenciales privadas; son identificadores de cliente.
class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCNDI-jH5QDXFbNaRccsD88t-uSZHrAOfQ',
    appId: '1:412844151845:android:02a231d6ca40e0c9e8dbcc',
    messagingSenderId: '412844151845',
    projectId: 'vkdeskapp',
    storageBucket: 'vkdeskapp.firebasestorage.app',
  );
}
