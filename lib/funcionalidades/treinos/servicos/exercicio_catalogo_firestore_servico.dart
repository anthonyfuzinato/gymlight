import 'package:cloud_firestore/cloud_firestore.dart';

class ExercicioCatalogoFirestoreServico {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _catalogo {
    return _db.collection('exercicios');
  }

  CollectionReference<Map<String, dynamic>> _meusExercicios(String uid) {
    return _db.collection('utilizadores').doc(uid).collection('meus_exercicios');
  }

  Future<List<Map<String, dynamic>>> buscarExercicios({
    required String uid,
  }) async {
    final globaisSnap = await _catalogo
        .where('ativo', isEqualTo: true)
        .orderBy('nome')
        .get();

    final meusSnap = await _meusExercicios(uid)
        .where('ativo', isEqualTo: true)
        .orderBy('nome')
        .get();

    final globais = globaisSnap.docs.map((doc) {
      final data = doc.data();

      return {
        'id': doc.id,
        'nome': (data['nome'] ?? '').toString(),
        'grupoMuscular': (data['grupoMuscular'] ?? '').toString(),
        'pontosBase': ((data['pontosBase'] ?? 0) as num).toInt(),
        'metBase': ((data['metBase'] ?? 3.5) as num).toDouble(),
        'origem': 'global',
        'personalizado': false,
      };
    }).toList();

    final personalizados = meusSnap.docs.map((doc) {
      final data = doc.data();

      return {
        'id': doc.id,
        'nome': (data['nome'] ?? '').toString(),
        'grupoMuscular': (data['grupoMuscular'] ?? '').toString(),
        'pontosBase': ((data['pontosBase'] ?? 8) as num).toInt(),
        'metBase': ((data['metBase'] ?? 3.5) as num).toDouble(),
        'origem': 'personalizado',
        'personalizado': true,
      };
    }).toList();

    return [...globais, ...personalizados];
  }
}