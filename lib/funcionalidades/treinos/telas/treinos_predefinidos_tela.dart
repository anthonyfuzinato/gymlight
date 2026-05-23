import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../tema/cores_app.dart';
import 'treino_ativo_tela.dart';

class TreinosPredefinidosTela extends StatefulWidget {
  const TreinosPredefinidosTela({super.key});

  @override
  State<TreinosPredefinidosTela> createState() => _TreinosPredefinidosTelaState();
}

class _TreinosPredefinidosTelaState extends State<TreinosPredefinidosTela> {
  bool _carregando = true;
  String _objetivoAluno = '';

  final List<Map<String, dynamic>> _treinos = [

  // FULL BODY
  {
    'nome': 'Full Body Iniciante',
    'objetivo': 'Manter forma',
    'nivel': 'Iniciante',
    'descricao':
        'Treino equilibrado para trabalhar o corpo inteiro e melhorar a condição física geral.',
    'exercicios': [
      {
        'nome': 'Agachamento',
        'grupoMuscular': 'pernas',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Supino Reto',
        'grupoMuscular': 'peito',
        'series': 3,
        'reps': 10,
        'carga': 0.0,
      },
      {
        'nome': 'Puxada Alta',
        'grupoMuscular': 'costas',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Leg Press',
        'grupoMuscular': 'pernas',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Desenvolvimento Ombro',
        'grupoMuscular': 'ombros',
        'series': 3,
        'reps': 10,
        'carga': 0.0,
      },
    ],
  },

  // HIPERTROFIA
  {
    'nome': 'Hipertrofia',
    'objetivo': 'Ganhar massa muscular',
    'nivel': 'Intermédio',
    'descricao':
        'Treino focado em hipertrofia muscular com exercícios compostos e acessórios.',
    'exercicios': [
      {
        'nome': 'Supino Reto',
        'grupoMuscular': 'peito',
        'series': 4,
        'reps': 8,
        'carga': 0.0,
      },
      {
        'nome': 'Remada Curvada',
        'grupoMuscular': 'costas',
        'series': 4,
        'reps': 10,
        'carga': 0.0,
      },
      {
        'nome': 'Agachamento',
        'grupoMuscular': 'pernas',
        'series': 4,
        'reps': 8,
        'carga': 0.0,
      },
      {
        'nome': 'Levantamento Terra Romeno',
        'grupoMuscular': 'posterior',
        'series': 3,
        'reps': 10,
        'carga': 0.0,
      },
      {
        'nome': 'Rosca Direta',
        'grupoMuscular': 'bíceps',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Tríceps Corda',
        'grupoMuscular': 'tríceps',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
    ],
  },

  // PERDA DE PESO
  {
    'nome': 'Perda de Peso',
    'objetivo': 'Perder peso',
    'nivel': 'Iniciante',
    'descricao':
        'Treino com maior gasto calórico. Recomenda-se complementar com 25 a 45 minutos de cardio.',
    'exercicios': [
      {
        'nome': 'Agachamento Livre',
        'grupoMuscular': 'pernas',
        'series': 3,
        'reps': 15,
        'carga': 0.0,
      },
      {
        'nome': 'Flexões',
        'grupoMuscular': 'peito',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Afundos',
        'grupoMuscular': 'pernas',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Remada Máquina',
        'grupoMuscular': 'costas',
        'series': 3,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Abdominal',
        'grupoMuscular': 'abdomen',
        'series': 3,
        'reps': 20,
        'carga': 0.0,
      },
    ],
  },

  // RESISTÊNCIA
  {
    'nome': 'Resistência',
    'objetivo': 'Melhorar resistência',
    'nivel': 'Intermédio',
    'descricao':
        'Treino focado em resistência muscular e condicionamento físico.',
    'exercicios': [
      {
        'nome': 'Burpees',
        'grupoMuscular': 'corpo todo',
        'series': 4,
        'reps': 12,
        'carga': 0.0,
      },
      {
        'nome': 'Agachamento Livre',
        'grupoMuscular': 'pernas',
        'series': 4,
        'reps': 15,
        'carga': 0.0,
      },
      {
        'nome': 'Flexões',
        'grupoMuscular': 'peito',
        'series': 4,
        'reps': 15,
        'carga': 0.0,
      },
      {
        'nome': 'Remada Máquina',
        'grupoMuscular': 'costas',
        'series': 4,
        'reps': 15,
        'carga': 0.0,
      },
      {
        'nome': 'Abdominal',
        'grupoMuscular': 'abdomen',
        'series': 4,
        'reps': 20,
        'carga': 0.0,
      },
    ],
  },

  // FORÇA
  {
    'nome': 'Aumento de Força',
    'objetivo': 'Aumentar força',
    'nivel': 'Avançado',
    'descricao':
        'Treino focado em força máxima com exercícios compostos e cargas elevadas.',
    'exercicios': [
      {
        'nome': 'Supino Reto',
        'grupoMuscular': 'peito',
        'series': 5,
        'reps': 5,
        'carga': 0.0,
      },
      {
        'nome': 'Agachamento',
        'grupoMuscular': 'pernas',
        'series': 5,
        'reps': 5,
        'carga': 0.0,
      },
      {
        'nome': 'Levantamento Terra',
        'grupoMuscular': 'costas',
        'series': 5,
        'reps': 5,
        'carga': 0.0,
      },
      {
        'nome': 'Desenvolvimento Militar',
        'grupoMuscular': 'ombros',
        'series': 4,
        'reps': 6,
        'carga': 0.0,
      },
      {
        'nome': 'Barra Fixa',
        'grupoMuscular': 'costas',
        'series': 4,
        'reps': 6,
        'carga': 0.0,
      },
    ],
  },
];

  @override
  void initState() {
    super.initState();
    _carregarObjetivo();
  }

  Future<void> _carregarObjetivo() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      setState(() => _carregando = false);
      return;
    }

    final doc = await FirebaseFirestore.instance
        .collection('alunos')
        .doc(user.uid)
        .get();

    final data = doc.data() ?? {};

    if (!mounted) return;

    setState(() {
      _objetivoAluno = (data['objetivo'] ?? '').toString();
      _carregando = false;
    });
  }

  List<Map<String, dynamic>> get _treinosFiltrados {
    if (_objetivoAluno.trim().isEmpty) return _treinos;

    final recomendados = _treinos.where((treino) {
      return treino['objetivo'].toString().toLowerCase() ==
          _objetivoAluno.toLowerCase();
    }).toList();

    if (recomendados.isEmpty) return _treinos;

    return [
      ...recomendados,
      ..._treinos.where((t) => !recomendados.contains(t)),
    ];
  }

  void _abrirTreino(Map<String, dynamic> treino) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TreinoAtivoTela(treinoPredefinido: treino),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final treinos = _treinosFiltrados;

    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: _carregando
            ? const Center(
                child: CircularProgressIndicator(color: CoresApp.amarelo),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: CoresApp.amarelo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Treinos predefinidos',
                        style: TextStyle(
                          color: CoresApp.amarelo,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _objetivoAluno.isEmpty
                        ? 'Escolhe um treino para começar.'
                        : 'Objetivo atual: $_objetivoAluno',
                    style: TextStyle(
                      color: CoresApp.textoFraco.withValues(alpha: 0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...treinos.map((treino) {
                    final recomendado = treino['objetivo']
                            .toString()
                            .toLowerCase() ==
                        _objetivoAluno.toLowerCase();

                    return _CardTreinoPredefinido(
                      treino: treino,
                      recomendado: recomendado,
                      aoClicar: () => _abrirTreino(treino),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}

class _CardTreinoPredefinido extends StatelessWidget {
  const _CardTreinoPredefinido({
    required this.treino,
    required this.recomendado,
    required this.aoClicar,
  });

  final Map<String, dynamic> treino;
  final bool recomendado;
  final VoidCallback aoClicar;

  @override
  Widget build(BuildContext context) {
    final exercicios = List<Map<String, dynamic>>.from(treino['exercicios']);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: recomendado
              ? CoresApp.amarelo
              : CoresApp.amarelo.withValues(alpha: 0.35),
          width: recomendado ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recomendado)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: CoresApp.amarelo.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'RECOMENDADO PARA TI',
                style: TextStyle(
                  color: CoresApp.amarelo,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          Text(
            treino['nome'].toString(),
            style: const TextStyle(
              color: CoresApp.amarelo,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            treino['descricao'].toString(),
            style: TextStyle(
              color: CoresApp.textoFraco.withValues(alpha: 0.9),
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _InfoTreino(texto: treino['objetivo'].toString()),
              const SizedBox(width: 8),
              _InfoTreino(texto: treino['nivel'].toString()),
              const SizedBox(width: 8),
              _InfoTreino(texto: '${exercicios.length} exercícios'),
            ],
          ),
          const SizedBox(height: 14),
          ...exercicios.take(3).map((e) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.fitness_center,
                    color: CoresApp.amarelo,
                    size: 15,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      e['nome'].toString(),
                      style: const TextStyle(
                        color: CoresApp.texto,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    e['tipo'] == 'tempo'
                    ? '${e['minutos'] ?? 0}m ${e['segundos'] ?? 0}s'
                    : '${e['series']}x${e['reps']}',
                    style: TextStyle(
                      color: CoresApp.textoFraco.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
          if (exercicios.length > 3)
            Text(
              '+ ${exercicios.length - 3} exercícios',
              style: TextStyle(
                color: CoresApp.textoFraco.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: aoClicar,
              icon: const Icon(Icons.play_arrow, size: 20),
              label: const Text('Iniciar este treino'),
              style: ElevatedButton.styleFrom(
                backgroundColor: CoresApp.amarelo,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTreino extends StatelessWidget {
  const _InfoTreino({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: CoresApp.amarelo.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          texto,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: CoresApp.amarelo,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}