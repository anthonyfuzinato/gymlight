import 'package:firebase_auth/firebase_auth.dart';

import 'aluno_firestore_servico.dart';
import 'auth_servico.dart';
import 'utilizador_firestore_servico.dart';

class RegistroServico {
  final AuthServico _authServico = AuthServico();
  final UtilizadorFirestoreServico _utilizadorServico =
      UtilizadorFirestoreServico();
  final AlunoFirestoreServico _alunoServico = AlunoFirestoreServico();

  Future<void> criarConta({
    required String nome,
    required String email,
    required String nif,
    required String morada,
    required String codigoPostal,
    required String senha,
  }) async {
    final nifExiste = await _utilizadorServico.nifJaExiste(nif);
    if (nifExiste) {
      throw Exception('Já existe uma conta com este NIF.');
    }

    UserCredential credencial;

    try {
      credencial = await _authServico.criarConta(
        email: email,
        senha: senha,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_traduzirErroAuth(e));
    }

    final uid = credencial.user?.uid;
    if (uid == null) {
      throw Exception('Não foi possível criar o utilizador.');
    }

    await _utilizadorServico.criarUtilizador(
      uid: uid,
      nome: nome,
      emailReal: email,
      nif: nif,
      morada: morada,
      codigoPostal: codigoPostal,
      perfil: 'm',
    );

    await _alunoServico.criarAlunoInicial(uid: uid);
  }

  String _traduzirErroAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Este email já está a ser usado.';
      case 'invalid-email':
        return 'Email inválido.';
      case 'weak-password':
        return 'A palavra-passe é demasiado fraca.';
      case 'operation-not-allowed':
        return 'Registo por email não está ativo no Firebase.';
      case 'network-request-failed':
        return 'Erro de ligação. Verifica a internet.';
      default:
        return e.message ?? 'Não foi possível criar a conta.';
    }
  }
}