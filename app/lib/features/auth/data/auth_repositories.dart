import 'package:firebase_auth/firebase_auth.dart';

import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this.auth);

  final FirebaseAuth auth;

  @override
  bool get authenticated => auth.currentUser != null;

  @override
  Stream<bool> get authChanges =>
      auth.authStateChanges().map((user) => user != null);

  @override
  Future<void> signIn({required String email, required String password}) async {
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  @override
  Future<void> signOut() => auth.signOut();
}
