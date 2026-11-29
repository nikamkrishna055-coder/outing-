abstract class AuthRepository {
  bool get authenticated;
  Stream<bool> get authChanges;
  Future<void> signIn({required String email, required String password});
  Future<void> createAccount({required String email, required String password});
  Future<void> signOut();
}
