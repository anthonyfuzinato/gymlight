import 'package:firebase_auth/firebase_auth.dart';

class AuthServico {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get utilizadorAtual => _auth.currentUser;

  Stream<User?> get estadoAuth => _auth.authStateChanges();

  Future<UserCredential> criarConta({
    required String email,
    required String senha,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: senha,
    );
  }

  Future<UserCredential> entrarComEmail({
    required String email,
    required String senha,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: senha,
    );
  }

  Future<void> sair() {
    return _auth.signOut();
  }
}