import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/regras_ranking.dart';

class RankingFirestoreServico {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) {
    return _db.collection('utilizadores').doc(uid);
  }

  Future<void> inicializarRankingSeNaoExistir(String uid) async {
    final doc = await _userRef(uid).get();
    final data = doc.data();

    if (data != null && data['ranking'] != null) return;

    final rankingInicial = RegrasRanking.rankingInicial();

    await _userRef(uid).set({
      'ranking': rankingInicial,
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> obterRanking(String uid) async {
    final doc = await _userRef(uid).get();
    final data = doc.data();

    if (data == null) return null;

    return Map<String, dynamic>.from(data['ranking'] ?? {});
  }

  Future<void> adicionarPontos({
    required String uid,
    required String grupoMuscular,
    required int pontos,
  }) async {
    if (pontos <= 0) return;

    await inicializarRankingSeNaoExistir(uid);

    final rankingAtual = await obterRanking(uid) ?? {};
    final rankingNovo = Map<String, dynamic>.from(rankingAtual);

    void somar(String chave) {
      final atual = Map<String, dynamic>.from(rankingNovo[chave] ?? {});
      final pontosAtuais = ((atual['pontos'] ?? 0) as num).toInt();
      rankingNovo[chave] = RegrasRanking.calcularRanking(pontosAtuais + pontos);
    }

    somar('geral');
    somar(grupoMuscular);

    await _userRef(uid).set({
      'ranking': rankingNovo,
    }, SetOptions(merge: true));
  }
}