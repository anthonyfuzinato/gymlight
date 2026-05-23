import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TreinoFirestoreServico {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> _treinoRef({
    required String uid,
    required String treinoId,
  }) {
    return _db
        .collection('utilizadores')
        .doc(uid)
        .collection('treinos')
        .doc(treinoId);
  }

  Future<String> criarTreino() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Utilizador não autenticado.');
    }

    final alunoDoc = await _db.collection('alunos').doc(user.uid).get();
    final aluno = alunoDoc.data();

    final pesoAluno = ((aluno?['peso'] ?? 70) as num).toDouble();

    final ref = _db
        .collection('utilizadores')
        .doc(user.uid)
        .collection('treinos')
        .doc();

    await ref.set({
      'uid': user.uid,
      'treinoId': ref.id,
      'dataInicio': FieldValue.serverTimestamp(),
      'dataFim': null,
      'duracaoSegundos': 0,
      'calorias': 0.0,
      'metMedio': 3.5,
      'pesoAluno': pesoAluno,
      'pontosTotais': 0,
      'totalExercicios': 0,
      'totalSeries': 0,
      'gruposMusculares': [],
      'finalizado': false,
      'origem': 'manual',
      'bloqueado': false,
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });

    return ref.id;
  }

  Future<void> atualizarDuracaoECalorias({
    required String uid,
    required String treinoId,
    required int duracaoSegundos,
  }) async {
    final treinoRef = _treinoRef(uid: uid, treinoId: treinoId);
    final treinoDoc = await treinoRef.get();

    final data = treinoDoc.data() ?? {};
    final pesoAluno = ((data['pesoAluno'] ?? 70) as num).toDouble();
    final metMedio = ((data['metMedio'] ?? 3.5) as num).toDouble();

    final horas = duracaoSegundos / 3600;
    final calorias = metMedio * pesoAluno * horas;

    await treinoRef.set({
      'duracaoSegundos': duracaoSegundos,
      'calorias': calorias,
      'atualizadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>> finalizarTreino({
    required String uid,
    required String treinoId,
    required int duracaoSegundos,
  }) async {
    final treinoRef = _treinoRef(uid: uid, treinoId: treinoId);
    final treinoDoc = await treinoRef.get();

    if (!treinoDoc.exists) {
      throw Exception('Treino não encontrado.');
    }

    final exerciciosSnap = await treinoRef.collection('exercicios').get();

    int pontosTotais = 0;
    int totalSeries = 0;
    double somaMet = 0;
    final grupos = <String>{};

    for (final doc in exerciciosSnap.docs) {
      final data = doc.data();

      pontosTotais += ((data['pontosTotais'] ?? 0) as num).toInt();
      somaMet += ((data['metBase'] ?? 3.5) as num).toDouble();

      final grupo = (data['grupoMuscular'] ?? '').toString().trim();
      if (grupo.isNotEmpty) grupos.add(grupo);

      final series = data['series'];
      if (series is List) {
        totalSeries += series.length;
      }
    }

    final totalExercicios = exerciciosSnap.docs.length;
    final metMedio = totalExercicios == 0 ? 3.5 : somaMet / totalExercicios;

    final treinoData = treinoDoc.data() ?? {};
    final pesoAluno = ((treinoData['pesoAluno'] ?? 70) as num).toDouble();

    final horas = duracaoSegundos / 3600;
    final calorias = metMedio * pesoAluno * horas;

    final resumo = {
      'duracaoSegundos': duracaoSegundos,
      'calorias': calorias,
      'metMedio': metMedio,
      'pontosTotais': pontosTotais,
      'totalExercicios': totalExercicios,
      'totalSeries': totalSeries,
      'gruposMusculares': grupos.toList(),
      'finalizado': true,
      'dataFim': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    };

    await treinoRef.set(resumo, SetOptions(merge: true));

    return {
      'treinoId': treinoId,
      'duracaoSegundos': duracaoSegundos,
      'calorias': calorias,
      'pontosTotais': pontosTotais,
      'totalExercicios': totalExercicios,
      'totalSeries': totalSeries,
      'gruposMusculares': grupos.toList(),
    };
  }
}