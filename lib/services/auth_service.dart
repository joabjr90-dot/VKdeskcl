import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/app_user.dart';

/// Todo lo relacionado con sesión y perfil de empleado.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? db, GoogleSignIn? google})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _google = google ?? GoogleSignIn();

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final GoogleSignIn _google;

  Stream<User?> get authChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// UID de la sesión activa ('' si ya se cerró la sesión).
  String get uid => _auth.currentUser?.uid ?? '';

  /// Nombre para mostrar de la persona con sesión activa.
  String get displayName {
    final user = _auth.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return user?.email ?? 'Empleado';
  }

  DocumentReference<Map<String, dynamic>> _profileRef(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _ensureProfile(cred.user!);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    await _ensureProfile(user, name: name.trim());
  }

  /// Devuelve false si la persona cerró la ventana de Google sin elegir cuenta.
  Future<bool> signInWithGoogle() async {
    final account = await _google.signIn();
    if (account == null) return false;
    final tokens = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: tokens.accessToken,
      idToken: tokens.idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    await _ensureProfile(cred.user!);
    return true;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {
      // Si no había sesión de Google, no hay nada que cerrar.
    }
    await _auth.signOut();
  }

  Stream<AppUser> watchProfile() {
    final user = _auth.currentUser!;
    return _profileRef(user.uid).snapshots().map(
          (doc) => AppUser.fromDoc(
            doc,
            fallbackName: user.displayName ?? 'Empleado',
            fallbackEmail: user.email ?? '',
          ),
        );
  }

  Future<void> _ensureProfile(User user, {String? name}) async {
    final ref = _profileRef(user.uid);
    final doc = await ref.get();
    if (doc.exists) return;
    await ref.set({
      'name': name ?? user.displayName ?? user.email ?? 'Empleado',
      'email': user.email ?? '',
      'role': 'employee',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
