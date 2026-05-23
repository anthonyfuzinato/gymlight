import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../tema/cores_app.dart';

class EstatisticasTela extends StatefulWidget {
  const EstatisticasTela({super.key});

  @override
  State<EstatisticasTela> createState() => _EstatisticasTelaState();
}

class _EstatisticasTelaState extends State<EstatisticasTela> {
  String _filtro = '30d';

  DateTime? get _dataMinima {
    final agora = DateTime.now();

    if (_filtro == '7d') {
      return agora.subtract(const Duration(days: 7));
    }

    if (_filtro == '30d') {
      return agora.subtract(const Duration(days: 30));
    }

    return null;
  }

  String _formatarDuracao(int segundos) {
    final horas = segundos ~/ 3600;
    final minutos = (segundos % 3600) ~/ 60;

    if (horas > 0) {
      return '${horas}h ${minutos}m';
    }

    return '${minutos}m';
  }

  String _textoBonito(String texto) {
    return texto
        .replaceAll('_', ' ')
        .split(' ')
        .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _streamTreinos() {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('utilizadores')
        .doc(uid)
        .collection('treinos')
        .where('finalizado', isEqualTo: true)
        .snapshots();
  }

  Map<String, dynamic> _calcular(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final totalTreinos = docs.length;

    int pontos = 0;
    int segundos = 0;
    int series = 0;
    int exercicios = 0;
    double calorias = 0;

    final grupos = <String, int>{};
    final pontosPorTreino = <int>[];

    for (final doc in docs) {
      final data = doc.data();

      final p = ((data['pontosTotais'] ?? 0) as num).toInt();
      final d = ((data['duracaoSegundos'] ?? 0) as num).toInt();
      final s = ((data['totalSeries'] ?? 0) as num).toInt();
      final e = ((data['totalExercicios'] ?? 0) as num).toInt();
      final c = ((data['calorias'] ?? 0) as num).toDouble();

      pontos += p;
      segundos += d;
      series += s;
      exercicios += e;
      calorias += c;
      pontosPorTreino.add(p);

      final gruposRaw = List.from(data['gruposMusculares'] ?? []);
      for (final item in gruposRaw) {
        final grupo = item.toString().trim();
        if (grupo.isEmpty) continue;
        grupos[grupo] = (grupos[grupo] ?? 0) + 1;
      }
    }

    String grupoMaisTreinado = '-';

    if (grupos.isNotEmpty) {
      final ordenados = grupos.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      grupoMaisTreinado = _textoBonito(ordenados.first.key);
    }

    return {
      'totalTreinos': totalTreinos,
      'pontos': pontos,
      'segundos': segundos,
      'series': series,
      'exercicios': exercicios,
      'calorias': calorias,
      'mediaDuracao': totalTreinos == 0 ? 0 : segundos ~/ totalTreinos,
      'grupoMaisTreinado': grupoMaisTreinado,
      'grupos': grupos,
      'pontosPorTreino': pontosPorTreino,
    };
  }

  @override
  Widget build(BuildContext context) {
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
                      'Estatísticas',
                      style: TextStyle(
                        color: CoresApp.amarelo,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
              child: Row(
                children: [
                  _FiltroChip(
                    texto: '7 dias',
                    ativo: _filtro == '7d',
                    aoClicar: () => setState(() => _filtro = '7d'),
                  ),
                  const SizedBox(width: 8),
                  _FiltroChip(
                    texto: '30 dias',
                    ativo: _filtro == '30d',
                    aoClicar: () => setState(() => _filtro = '30d'),
                  ),
                  const SizedBox(width: 8),
                  _FiltroChip(
                    texto: 'Tudo',
                    ativo: _filtro == 'all',
                    aoClicar: () => setState(() => _filtro = 'all'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _streamTreinos(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Text(
                          'Erro ao carregar estatísticas.\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w700,
                          ),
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

                  var docs = snapshot.data!.docs;

                  final dataMinima = _dataMinima;

                  if (dataMinima != null) {
                    docs = docs.where((doc) {
                      final dataInicio = doc.data()['dataInicio'];

                      if (dataInicio is! Timestamp) return false;

                      final data = dataInicio.toDate();

                      return data.isAfter(dataMinima) ||
                          data.isAtSameMomentAs(dataMinima);
                    }).toList();
                  }

                  docs.sort((a, b) {
                    final da = a.data()['dataInicio'];
                    final db = b.data()['dataInicio'];

                    if (da is! Timestamp || db is! Timestamp) return 0;

                    return da.compareTo(db);
                  });

                  final stats = _calcular(docs);

                  if (docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Text(
                          'Ainda não há treinos finalizados neste período.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: CoresApp.textoFraco.withValues(alpha: 0.9),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                    children: [
                      _CardPrincipal(
                        treinos: stats['totalTreinos'] as int,
                        pontos: stats['pontos'] as int,
                        calorias: stats['calorias'] as double,
                        duracao: _formatarDuracao(stats['segundos'] as int),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniCard(
                              titulo: 'Média',
                              valor: _formatarDuracao(
                                stats['mediaDuracao'] as int,
                              ),
                              icone: Icons.av_timer,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MiniCard(
                              titulo: 'Séries',
                              valor: '${stats['series']}',
                              icone: Icons.format_list_numbered,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniCard(
                              titulo: 'Exercícios',
                              valor: '${stats['exercicios']}',
                              icone: Icons.fitness_center,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MiniCard(
                              titulo: 'Mais treinado',
                              valor: stats['grupoMaisTreinado'].toString(),
                              icone: Icons.bolt,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _GraficoPontos(
                        valores: List<int>.from(stats['pontosPorTreino']),
                      ),
                      const SizedBox(height: 18),
                      _GraficoMusculos(
                        grupos: Map<String, int>.from(stats['grupos'] as Map),
                        textoBonito: _textoBonito,
                      ),
                    ],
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

class _CardPrincipal extends StatelessWidget {
  const _CardPrincipal({
    required this.treinos,
    required this.pontos,
    required this.calorias,
    required this.duracao,
  });

  final int treinos;
  final int pontos;
  final double calorias;
  final String duracao;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.85),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumo do período',
            style: TextStyle(
              color: CoresApp.amarelo,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ValorPrincipal(
                  titulo: 'Treinos',
                  valor: '$treinos',
                ),
              ),
              Expanded(
                child: _ValorPrincipal(
                  titulo: 'Pontos',
                  valor: '$pontos',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ValorPrincipal(
                  titulo: 'Calorias',
                  valor: calorias.toStringAsFixed(0),
                ),
              ),
              Expanded(
                child: _ValorPrincipal(
                  titulo: 'Tempo',
                  valor: duracao,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ValorPrincipal extends StatelessWidget {
  const _ValorPrincipal({
    required this.titulo,
    required this.valor,
  });

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(
            color: CoresApp.textoFraco.withValues(alpha: 0.9),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            color: CoresApp.texto,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.titulo,
    required this.valor,
    required this.icone,
  });

  final String titulo;
  final String valor;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icone,
            color: CoresApp.amarelo,
            size: 21,
          ),
          const Spacer(),
          Text(
            titulo,
            style: TextStyle(
              color: CoresApp.textoFraco.withValues(alpha: 0.9),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: CoresApp.texto,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _GraficoPontos extends StatelessWidget {
  const _GraficoPontos({
    required this.valores,
  });

  final List<int> valores;

  @override
  Widget build(BuildContext context) {
    final ultimos = valores.length > 8
        ? valores.sublist(valores.length - 8)
        : valores;

    final maior = ultimos.isEmpty
        ? 1
        : ultimos.reduce((a, b) => a > b ? a : b).clamp(1, 999999);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pontos por treino',
            style: TextStyle(
              color: CoresApp.amarelo,
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 138,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: ultimos.map((valor) {
                final altura = 16 + (valor / maior) * 92;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 14,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$valor',
                              style: TextStyle(
                                color: CoresApp.textoFraco.withValues(
                                  alpha: 0.9,
                                ),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          height: altura,
                          decoration: BoxDecoration(
                            color: CoresApp.amarelo,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _GraficoMusculos extends StatelessWidget {
  const _GraficoMusculos({
    required this.grupos,
    required this.textoBonito,
  });

  final Map<String, int> grupos;
  final String Function(String) textoBonito;

  @override
  Widget build(BuildContext context) {
    final lista = grupos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final top = lista.take(6).toList();
    final maior = top.isEmpty ? 1 : top.first.value;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Músculos mais treinados',
            style: TextStyle(
              color: CoresApp.amarelo,
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 14),
          if (top.isEmpty)
            Text(
              'Sem grupos musculares neste período.',
              style: TextStyle(
                color: CoresApp.textoFraco.withValues(alpha: 0.9),
              ),
            )
          else
            ...top.map((item) {
              final largura = item.value / maior;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          textoBonito(item.key),
                          style: const TextStyle(
                            color: CoresApp.texto,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${item.value}x',
                          style: const TextStyle(
                            color: CoresApp.amarelo,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: largura,
                        minHeight: 8,
                        backgroundColor:
                            CoresApp.amarelo.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          CoresApp.amarelo,
                        ),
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

class _FiltroChip extends StatelessWidget {
  const _FiltroChip({
    required this.texto,
    required this.ativo,
    required this.aoClicar,
  });

  final String texto;
  final bool ativo;
  final VoidCallback aoClicar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoClicar,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: ativo
              ? CoresApp.amarelo.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: ativo
                ? CoresApp.amarelo
                : CoresApp.amarelo.withValues(alpha: 0.38),
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: ativo
                ? CoresApp.amarelo
                : CoresApp.amarelo.withValues(alpha: 0.75),
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}