import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../tema/cores_app.dart';

class DetalheTreinoTela extends StatelessWidget {
  const DetalheTreinoTela({super.key});

  String _textoBonito(String texto) {
    return texto
        .replaceAll('_', ' ')
        .split(' ')
        .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final treinoId = ModalRoute.of(context)?.settings.arguments as String?;

    if (treinoId == null || treinoId.isEmpty) {
      return const Scaffold(
        backgroundColor: CoresApp.fundo,
        body: Center(
          child: Text(
            'Treino inválido.',
            style: TextStyle(color: CoresApp.texto),
          ),
        ),
      );
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        backgroundColor: CoresApp.fundo,
        body: Center(
          child: Text(
            'Sessão expirada.',
            style: TextStyle(color: CoresApp.texto),
          ),
        ),
      );
    }

    final stream = FirebaseFirestore.instance
        .collection('utilizadores')
        .doc(uid)
        .collection('treinos')
        .doc(treinoId)
        .collection('exercicios')
        .orderBy('ordem')
        .snapshots();

    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: CoresApp.amarelo,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Detalhes do treino',
                      style: TextStyle(
                        color: CoresApp.amarelo,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: stream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: CoresApp.amarelo,
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return Center(
                      child: Text(
                        'Este treino não tem exercícios.',
                        style: TextStyle(
                          color: CoresApp.textoFraco.withValues(alpha: 0.9),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final data = docs[index].data();

                      return _CardExercicioDetalhe(
                        nome: (data['nome'] ?? '').toString(),
                        grupo: _textoBonito(
                          (data['grupoMuscular'] ?? '').toString(),
                        ),
                        pontos: ((data['pontosTotais'] ?? 0) as num).toInt(),
                        series: List<Map<String, dynamic>>.from(
                          data['series'] ?? [],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardExercicioDetalhe extends StatelessWidget {
  const _CardExercicioDetalhe({
    required this.nome,
    required this.grupo,
    required this.pontos,
    required this.series,
  });

  final String nome;
  final String grupo;
  final int pontos;
  final List<Map<String, dynamic>> series;

  String _formatarCarga(dynamic valor) {
    if (valor == null) return '-';

    final numero = (valor as num).toDouble();

    if (numero % 1 == 0) {
      return numero.toInt().toString();
    }

    return numero.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.75),
          width: 1.15,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fitness_center,
                color: CoresApp.amarelo,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  nome,
                  style: const TextStyle(
                    color: CoresApp.amarelo,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CoresApp.amarelo,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$pontos pts',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          if (grupo.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              grupo,
              style: TextStyle(
                color: CoresApp.textoFraco.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  'SET',
                  style: TextStyle(
                    color: CoresApp.textoFraco,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(width: 10),
              SizedBox(
                width: 80,
                child: Text(
                  'KG',
                  style: TextStyle(
                    color: CoresApp.textoFraco,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(width: 10),
              SizedBox(
                width: 70,
                child: Text(
                  'REPS',
                  style: TextStyle(
                    color: CoresApp.textoFraco,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Spacer(),
              Text(
                'PTS',
                style: TextStyle(
                  color: CoresApp.textoFraco,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (series.isEmpty)
            Text(
              'Sem séries registadas.',
              style: TextStyle(
                color: CoresApp.textoFraco.withValues(alpha: 0.85),
                fontSize: 13,
              ),
            )
          else
            ...series.map((serie) {
              final numero = ((serie['numero'] ?? 0) as num).toInt();
              final reps = ((serie['reps'] ?? 0) as num).toInt();
              final pontosSerie = ((serie['pontos'] ?? 0) as num).toInt();

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    _CelulaSerie(texto: '$numero', largura: 44),
                    const SizedBox(width: 10),
                    _CelulaSerie(
                      texto: _formatarCarga(serie['carga']),
                      largura: 80,
                    ),
                    const SizedBox(width: 10),
                    _CelulaSerie(texto: '$reps', largura: 70),
                    const Spacer(),
                    Text(
                      '$pontosSerie',
                      style: const TextStyle(
                        color: CoresApp.amarelo,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _CelulaSerie extends StatelessWidget {
  const _CelulaSerie({
    required this.texto,
    required this.largura,
  });

  final String texto;
  final double largura;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largura,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF050505),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.12),
        ),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: CoresApp.texto,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}