import 'package:cloud_firestore/cloud_firestore.dart';

class UtilizadorFirestoreServico {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref {
    return _db.collection('utilizadores');
  }

  Future<void> criarUtilizador({
    required String uid,
    required String nome,
    required String emailReal,
    required String nif,
    required String morada,
    required String codigoPostal,
    String perfil = 'm',
  }) async {
    await _ref.doc(uid).set({
      'nome': nome,
      'emailReal': emailReal,
      'nif': nif,
      'morada': morada,
      'codigoPostal': codigoPostal,
      'perfil': perfil,
      'ativo': true,
      'dataCriacao': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> obterPorUid(String uid) async {
    final doc = await _ref.doc(uid).get();
    return doc.data();
  }

  Future<Map<String, dynamic>?> obterPorNif(String nif) async {
    final snap = await _ref.where('nif', isEqualTo: nif).limit(1).get();

    if (snap.docs.isEmpty) return null;

    return {
      'uid': snap.docs.first.id,
      ...snap.docs.first.data(),
    };
  }

  Future<bool> nifJaExiste(String nif) async {
    final snap = await _ref.where('nif', isEqualTo: nif).limit(1).get();
    return snap.docs.isNotEmpty;
  }
}