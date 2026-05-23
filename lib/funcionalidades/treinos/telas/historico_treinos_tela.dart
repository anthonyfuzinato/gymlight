import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../tema/cores_app.dart';

class HistoricoTreinosTela extends StatelessWidget {
  const HistoricoTreinosTela({super.key});

  String _formatarData(Timestamp? ts) {
    if (ts == null) return '-';

    final d = ts.toDate();
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  String _formatarDuracao(int segundos) {
    final m = (segundos % 3600) ~/ 60;
    final s = segundos % 60;

    return '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  String _textoBonito(String texto) {
    return texto
        .replaceAll('_', ' ')
        .split(' ')
        .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final stream = FirebaseFirestore.instance
        .collection('utilizadores')
        .doc(uid)
        .collection('treinos')
        .where('finalizado', isEqualTo: true)
        .orderBy('finalizadoEm', descending: true)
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
                    icon: const Icon(Icons.arrow_back,
                        color: CoresApp.amarelo),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Histórico de treinos',
                    style: TextStyle(
                      color: CoresApp.amarelo,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: stream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          snapshot.error.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    );
                  }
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
                        'Ainda não tens treinos.',
                        style: TextStyle(
                          color:
                              CoresApp.textoFraco.withValues(alpha: 0.9),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final data = docs[i].data();

                      return _CardTreino(
                        treinoId: docs[i].id,
                        data: data,
                        formatarData: _formatarData,
                        formatarDuracao: _formatarDuracao,
                        textoBonito: _textoBonito,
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

class _CardTreino extends StatelessWidget {
  const _CardTreino({
    required this.treinoId,
    required this.data,
    required this.formatarData,
    required this.formatarDuracao,
    required this.textoBonito,
  });
  final String treinoId;
  final Map<String, dynamic> data;
  final String Function(Timestamp?) formatarData;
  final String Function(int) formatarDuracao;
  final String Function(String) textoBonito;

  @override
  Widget build(BuildContext context) {
    final pontos = (data['pontosTotais'] ?? 0) as int;
    final duracao = (data['duracaoSegundos'] ?? 0) as int;
    final calorias = (data['calorias'] ?? 0).toDouble();
    final exercicios = (data['totalExercicios'] ?? 0) as int;
    final series = (data['totalSeries'] ?? 0) as int;
    final grupos = List<String>.from(data['gruposMusculares'] ?? []);
    final dataInicio = data['dataInicio'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CoresApp.amarelo, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // topo
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  color: CoresApp.amarelo, size: 18),
              const SizedBox(width: 8),
              Text(
                formatarData(dataInicio),
                style: const TextStyle(
                  color: CoresApp.amarelo,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: CoresApp.amarelo,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$pontos pts',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              )
            ],
          ),

          const SizedBox(height: 14),

          _linha(Icons.timer, 'Duração', formatarDuracao(duracao)),
          _linha(Icons.local_fire_department, 'Calorias',
              '${calorias.toStringAsFixed(1)} kcal'),
          _linha(Icons.fitness_center, 'Exercícios', '$exercicios'),
          _linha(Icons.format_list_numbered, 'Séries', '$series'),

          const SizedBox(height: 10),

          if (grupos.isNotEmpty)
            Wrap(
              spacing: 8,
              children: grupos.map((g) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: CoresApp.amarelo),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    textoBonito(g),
                    style: const TextStyle(
                      color: CoresApp.amarelo,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/detalhe-treino',
                  arguments: treinoId,
                );
              },
              child: Text(
                'Ver detalhes >',
                style: TextStyle(
                  color: CoresApp.amarelo.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _linha(IconData icon, String label, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: CoresApp.amarelo),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: CoresApp.textoFraco.withValues(alpha: 0.9),
            ),
          ),
          const Spacer(),
          Text(
            valor,
            style: const TextStyle(
              color: CoresApp.texto,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}