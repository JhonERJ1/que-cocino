import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Error with a message ready to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Translates Firebase Auth error codes to Spanish messages.
String authErrorMessage(String code) => switch (code) {
  'invalid-credential' ||
  'user-not-found' ||
  'wrong-password' => 'Correo o contraseña incorrectos',
  'invalid-email' => 'El correo no es válido',
  'weak-password' => 'La contraseña es muy débil (mínimo 8 caracteres)',
  'email-already-in-use' => 'Ese correo ya está registrado',
  'network-request-failed' => 'Sin conexión. Revisa tu internet',
  'too-many-requests' => 'Demasiados intentos. Espera un momento',
  _ => 'Ocurrió un error. Intenta de nuevo',
};

class AuthRepository {
  AuthRepository(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  Future<void> register(String email, String password) => _guard(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  Future<void> signOut() => _auth.signOut();

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(authErrorMessage(e.code));
    } catch (_) {
      throw AuthFailure(authErrorMessage('unknown'));
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(FirebaseAuth.instance),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider).value?.uid,
);
