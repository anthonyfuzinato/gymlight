import 'package:firebase_auth/firebase_auth.dart';

import 'auth_servico.dart';
import 'utilizador_firestore_servico.dart';

class LoginServico {
  final AuthServico _authServico = AuthServico();

  final UtilizadorFirestoreServico _utilizadorServico =
      UtilizadorFirestoreServico();

  Future<void> entrarComNif({
    required String nif,
    required String senha,
  }) async {
    final utilizador = await _utilizadorServico.obterPorNif(nif);

    if (utilizador == null) {
      throw Exception('NIF não encontrado.');
    }

    final ativo = utilizador['ativo'] == true;

    if (!ativo) {
      throw Exception('Esta conta está desativada.');
    }

    final email = (utilizador['emailReal'] ?? '')
        .toString()
        .trim();

    if (email.isEmpty) {
      throw Exception(
        'Email associado ao NIF não encontrado.',
      );
    }

    await _authServico.entrarComEmail(
      email: email,
      senha: senha,
    );
  }

  Future<void> recuperarPassePorNif({
    required String nif,
  }) async {
    final utilizador = await _utilizadorServico.obterPorNif(nif);

    if (utilizador == null) {
      throw Exception('NIF não encontrado.');
    }

    final email = (utilizador['emailReal'] ?? '')
        .toString()
        .trim();

    if (email.isEmpty) {
      throw Exception(
        'Não foi encontrado um email associado.',
      );
    }

    await FirebaseAuth.instance.sendPasswordResetEmail(
      email: email,
    );
  }
}