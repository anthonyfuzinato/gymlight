import 'package:cloud_firestore/cloud_firestore.dart';

class AlunoFirestoreServico {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) {
    return _db.collection('alunos').doc(uid);
  }

  Future<void> criarAlunoInicial({
    required String uid,
  }) async {
    await _doc(uid).set({
      'uid': uid,
      'perfilCompleto': false,
      'peso': null,
      'altura': null,
      'imc': null,
      'sexo': null,
      'objetivo': null,
      'dataNascimento': null,
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> obterAluno(String uid) async {
    final doc = await _doc(uid).get();
    return doc.data();
  }

  Future<void> guardarPerfilFisico({
    required String uid,
    required double peso,
    required double altura,
    required double imc,
    required String sexo,
    required String objetivo,
    required DateTime dataNascimento,
  }) async {
    await _doc(uid).set({
      'uid': uid,
      'peso': peso,
      'altura': altura,
      'imc': imc,
      'sexo': sexo,
      'objetivo': objetivo,
      'dataNascimento': Timestamp.fromDate(dataNascimento),
      'perfilCompleto': true,
      'atualizadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}