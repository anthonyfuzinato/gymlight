import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/regras_ranking.dart';
import 'ranking_firestore_servico.dart';

class ExercicioTreinoFirestoreServico {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final RankingFirestoreServico _rankingServico = RankingFirestoreServico();

  CollectionReference<Map<String, dynamic>> _exerciciosRef({
    required String uid,
    required String treinoId,
  }) {
    return _db
        .collection('utilizadores')
        .doc(uid)
        .collection('treinos')
        .doc(treinoId)
        .collection('exercicios');
  }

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

  Future<String> adicionarExercicioAoTreino({
    required String uid,
    required String treinoId,
    required String exercicioId,
    required String nome,
    required String grupoMuscular,
    required int ordem,
    required int pontosBase,
    required double metBase,
    required bool personalizado,
  }) async {
    if (uid.trim().isEmpty) {
      throw Exception('Utilizador inválido.');
    }

    if (treinoId.trim().isEmpty) {
      throw Exception('Treino inválido.');
    }

    if (nome.trim().isEmpty) {
      throw Exception('Nome do exercício inválido.');
    }

    if (grupoMuscular.trim().isEmpty) {
      throw Exception('Grupo muscular inválido.');
    }

    final doc = await _exerciciosRef(
      uid: uid,
      treinoId: treinoId,
    ).add({
      'uid': uid,
      'treinoId': treinoId,
      'exercicioId': exercicioId,
      'nome': nome.trim(),
      'grupoMuscular': grupoMuscular.trim(),
      'ordem': ordem,
      'pontosBase': pontosBase,
      'metBase': metBase,
      'pontosTotais': 0,
      'personalizado': personalizado,
      'bloqueado': false,
      'series': [],
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });

    await _atualizarResumoTreino(
      uid: uid,
      treinoId: treinoId,
    );

    return doc.id;
  }

  Future<void> adicionarSerie({
    required String uid,
    required String treinoId,
    required String exercicioTreinoId,
    required int reps,
    required double carga,
  }) async {
    if (reps <= 0) {
      throw Exception('As repetições devem ser maiores que zero.');
    }

    if (carga < 0) {
      throw Exception('A carga não pode ser negativa.');
    }

    final docRef = _exerciciosRef(
      uid: uid,
      treinoId: treinoId,
    ).doc(exercicioTreinoId);

    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      throw Exception('Exercício do treino não encontrado.');
    }

    final data = snapshot.data() ?? {};
    final seriesAtuais = List<Map<String, dynamic>>.from(data['series'] ?? []);
    final pontosBase = ((data['pontosBase'] ?? 0) as num).toInt();
    final grupoMuscular = (data['grupoMuscular'] ?? '').toString();

    final numeroSerie = seriesAtuais.length + 1;

    final pontosSerie = RegrasRanking.calcularPontosSerie(
      pontosBase: pontosBase,
      reps: reps,
      carga: carga,
    );

    seriesAtuais.add({
      'numero': numeroSerie,
      'reps': reps,
      'carga': carga,
      'pontos': pontosSerie,
      'concluida': true,
    });

    final pontosTotaisExercicio = _somarPontosSeries(seriesAtuais);

    await docRef.update({
      'series': seriesAtuais,
      'pontosTotais': pontosTotaisExercicio,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });

    await _atualizarResumoTreino(
      uid: uid,
      treinoId: treinoId,
    );

    if (grupoMuscular.trim().isNotEmpty) {
      await _rankingServico.adicionarPontos(
        uid: uid,
        grupoMuscular: grupoMuscular,
        pontos: pontosSerie,
      );
    }
  }

  Future<void> atualizarSeries({
    required String uid,
    required String treinoId,
    required String exercicioTreinoId,
    required List<Map<String, dynamic>> series,
  }) async {
    final docRef = _exerciciosRef(
      uid: uid,
      treinoId: treinoId,
    ).doc(exercicioTreinoId);

    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      throw Exception('Exercício do treino não encontrado.');
    }

    final data = snapshot.data() ?? {};
    final pontosBase = ((data['pontosBase'] ?? 0) as num).toInt();

    final seriesNormalizadas = <Map<String, dynamic>>[];

    for (var i = 0; i < series.length; i++) {
      final serie = series[i];

      final reps = ((serie['reps'] ?? 0) as num).toInt();
      final carga = ((serie['carga'] ?? 0) as num).toDouble();

      if (reps <= 0) {
        throw Exception('Há uma série com repetições inválidas.');
      }

      if (carga < 0) {
        throw Exception('Há uma série com carga inválida.');
      }

      final pontos = RegrasRanking.calcularPontosSerie(
        pontosBase: pontosBase,
        reps: reps,
        carga: carga,
      );

      seriesNormalizadas.add({
        'numero': i + 1,
        'reps': reps,
        'carga': carga,
        'pontos': pontos,
        'concluida': serie['concluida'] ?? true,
      });
    }

    final pontosTotaisExercicio = _somarPontosSeries(seriesNormalizadas);

    await docRef.update({
      'series': seriesNormalizadas,
      'pontosTotais': pontosTotaisExercicio,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });

    await _atualizarResumoTreino(
      uid: uid,
      treinoId: treinoId,
    );
  }

  Future<void> removerExercicio({
    required String uid,
    required String treinoId,
    required String exercicioTreinoId,
  }) async {
    await _exerciciosRef(
      uid: uid,
      treinoId: treinoId,
    ).doc(exercicioTreinoId).delete();

    await _atualizarResumoTreino(
      uid: uid,
      treinoId: treinoId,
    );
  }

  int _somarPontosSeries(List<Map<String, dynamic>> series) {
    return series.fold<int>(
      0,
      (total, serie) => total + ((serie['pontos'] ?? 0) as num).toInt(),
    );
  }

  Future<void> _atualizarResumoTreino({
    required String uid,
    required String treinoId,
  }) async {
    final snap = await _exerciciosRef(
      uid: uid,
      treinoId: treinoId,
    ).get();

    int pontosTotais = 0;
    int totalSeries = 0;
    final grupos = <String>{};

    for (final doc in snap.docs) {
      final data = doc.data();

      pontosTotais += ((data['pontosTotais'] ?? 0) as num).toInt();

      final series = data['series'];
      if (series is List) {
        totalSeries += series.length;
      }

      final grupo = (data['grupoMuscular'] ?? '').toString().trim();
      if (grupo.isNotEmpty) {
        grupos.add(grupo);
      }
    }

    await _treinoRef(
      uid: uid,
      treinoId: treinoId,
    ).set({
      'pontosTotais': pontosTotais,
      'totalExercicios': snap.docs.length,
      'totalSeries': totalSeries,
      'gruposMusculares': grupos.toList(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}