import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../compartilhado/widgets/botao_gl.dart';
import '../../../tema/cores_app.dart';
import '../servicos/exercicio_catalogo_firestore_servico.dart';
import '../servicos/exercicio_treino_firestore_servico.dart';
import '../servicos/treino_firestore_servico.dart';
import 'treino_resumo_tela.dart';

class TreinoAtivoTela extends StatefulWidget {
  const TreinoAtivoTela({
    super.key,
    this.treinoPredefinido,
  });

  final Map<String, dynamic>? treinoPredefinido;

  @override
  State<TreinoAtivoTela> createState() => _TreinoAtivoTelaState();
}

class _TreinoAtivoTelaState extends State<TreinoAtivoTela> {
  final _treinoServico = TreinoFirestoreServico();
  final _catalogoServico = ExercicioCatalogoFirestoreServico();
  final _exercicioServico = ExercicioTreinoFirestoreServico();

  String? _uid;
  String? _treinoId;

  bool _carregando = true;
  bool _finalizando = false;
  bool _aSair = false;

  Timer? _timer;
  int _segundos = 0;

  @override
  void initState() {
    super.initState();
    _iniciarTreino();
  }

  @override
  void dispose() {
    _aSair = true;
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _iniciarTreino() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Utilizador não autenticado.');
      }

      _uid = user.uid;
      _treinoId = await _treinoServico.criarTreino();

      if (widget.treinoPredefinido != null) {
        await _carregarTreinoPredefinido(widget.treinoPredefinido!);
      }

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _aSair) return;
        setState(() => _segundos++);
      });
      
      if (!mounted) return;
      setState(() => _carregando = false);
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
      Navigator.pop(context);
    }
  }
  Future<void> _carregarTreinoPredefinido(Map<String, dynamic> treino) async {
  if (_uid == null || _treinoId == null) return;

  final exercicios = List<Map<String, dynamic>>.from(
    treino['exercicios'] ?? [],
  );

  for (var i = 0; i < exercicios.length; i++) {
    final exercicio = exercicios[i];

    final totalSeries = ((exercicio['series'] ?? 3) as num).toInt();
    final reps = ((exercicio['reps'] ?? 10) as num).toInt();

    final minutos = ((exercicio['minutos'] ?? 0) as num).toInt();

    final segundos = ((exercicio['segundos'] ?? 0) as num).toInt();

    final nomeExercicio = (exercicio['nome'] ?? '').toString().toLowerCase();
    final grupoExercicio = (exercicio['grupoMuscular'] ?? '').toString().toLowerCase();

    final bool ehTempo =
        exercicio['tipo'] == 'tempo' ||
        grupoExercicio == 'cardio' ||
        nomeExercicio.contains('esteira') ||
        nomeExercicio.contains('bicicleta') ||
        nomeExercicio.contains('prancha');

    final tipo = ehTempo ? 'tempo' : 'reps';
    final carga = ((exercicio['carga'] ?? 0) as num).toDouble();

    final series = List.generate(totalSeries, (index) {
      return {
        'numero': index + 1,
        'reps': reps,
        'minutos': minutos,
        'segundos': segundos,
        'tipo': tipo,
        'carga': carga,
      };
    });

    await FirebaseFirestore.instance
        .collection('utilizadores')
        .doc(_uid)
        .collection('treinos')
        .doc(_treinoId)
        .collection('exercicios')
        .add({
      'exercicioId': '',
      'nome': (exercicio['nome'] ?? '').toString(),
      'grupoMuscular': (exercicio['grupoMuscular'] ?? '').toString(),
      'ordem': i + 1,
      'series': series,
      'tipo': tipo,
      'pontosBase': 10,
      'metBase': 3.5,
      'personalizado': false,
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }
}
  String _tempoFormatado() {
    final horas = _segundos ~/ 3600;
    final minutos = (_segundos % 3600) ~/ 60;
    final segundos = _segundos % 60;

    return '${horas.toString().padLeft(2, '0')}:'
        '${minutos.toString().padLeft(2, '0')}:'
        '${segundos.toString().padLeft(2, '0')}';
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _streamExercicios() {
    if (_uid == null || _treinoId == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('utilizadores')
        .doc(_uid)
        .collection('treinos')
        .doc(_treinoId)
        .collection('exercicios')
        .orderBy('ordem')
        .snapshots();
  }

  Future<void> _abrirAdicionarExercicio() async {
    if (_uid == null || _treinoId == null) return;

    try {
      final exercicios = await _catalogoServico.buscarExercicios(uid: _uid!);

      if (!mounted) return;

      String pesquisa = '';
      String grupoSelecionado = 'todos';
      String origemSelecionada = 'todos';

      final grupos = <String>{
        'todos',
        ...exercicios
            .map((e) => (e['grupoMuscular'] ?? '').toString())
            .where((e) => e.trim().isNotEmpty),
      }.toList();

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: CoresApp.fundo,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              final lista = exercicios.where((exercicio) {
                final nome = (exercicio['nome'] ?? '').toString().toLowerCase();
                final grupo =
                    (exercicio['grupoMuscular'] ?? '').toString().toLowerCase();
                final origem =
                    (exercicio['origem'] ?? '').toString().toLowerCase();

                final batePesquisa = pesquisa.isEmpty ||
                    nome.contains(pesquisa.trim().toLowerCase());

                final bateGrupo = grupoSelecionado == 'todos' ||
                    grupo == grupoSelecionado.toLowerCase();

                final bateOrigem = origemSelecionada == 'todos' ||
                    origem == origemSelecionada.toLowerCase();

                return batePesquisa && bateGrupo && bateOrigem;
              }).toList();

              return SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    MediaQuery.of(context).viewInsets.bottom + 18,
                  ),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.78,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Adicionar exercício',
                          style: TextStyle(
                            color: CoresApp.amarelo,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          style: const TextStyle(color: CoresApp.texto),
                          decoration: InputDecoration(
                            hintText: 'Pesquisar exercício',
                            hintStyle: const TextStyle(
                              color: CoresApp.textoFraco,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: CoresApp.amarelo,
                            ),
                            filled: true,
                            fillColor: Colors.black,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: CoresApp.amarelo.withValues(alpha: 0.22),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: CoresApp.amarelo,
                              ),
                            ),
                          ),
                          onChanged: (valor) {
                            setModalState(() => pesquisa = valor);
                          },
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 34,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: grupos.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final grupo = grupos[index];

                              return _ChipFiltro(
                                texto: _textoBonito(grupo),
                                ativo: grupoSelecionado == grupo,
                                aoClicar: () {
                                  setModalState(() {
                                    grupoSelecionado = grupo;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _ChipFiltro(
                              texto: 'Todos',
                              ativo: origemSelecionada == 'todos',
                              aoClicar: () {
                                setModalState(() {
                                  origemSelecionada = 'todos';
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            _ChipFiltro(
                              texto: 'Global',
                              ativo: origemSelecionada == 'global',
                              aoClicar: () {
                                setModalState(() {
                                  origemSelecionada = 'global';
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            _ChipFiltro(
                              texto: 'Meu',
                              ativo: origemSelecionada == 'personalizado',
                              aoClicar: () {
                                setModalState(() {
                                  origemSelecionada = 'personalizado';
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: lista.isEmpty
                              ? Center(
                                  child: Text(
                                    'Nenhum exercício encontrado.',
                                    style: TextStyle(
                                      color: CoresApp.textoFraco
                                          .withValues(alpha: 0.9),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: lista.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final exercicio = lista[index];
                                    final nome =
                                        (exercicio['nome'] ?? '').toString();
                                    final grupo =
                                        (exercicio['grupoMuscular'] ?? '')
                                            .toString();
                                    final origem =
                                        (exercicio['origem'] ?? '').toString();

                                    return InkWell(
                                      onTap: () async {
                                        await _adicionarExercicio(exercicio);

                                        if (!mounted) return;
                                        Navigator.pop(context);
                                      },
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: CoresApp.amarelo
                                                .withValues(alpha: 0.22),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.fitness_center,
                                              color: CoresApp.amarelo,
                                              size: 19,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    nome,
                                                    style: const TextStyle(
                                                      color: CoresApp.amarelo,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    _textoBonito(grupo),
                                                    style: TextStyle(
                                                      color: CoresApp.textoFraco
                                                          .withValues(
                                                        alpha: 0.9,
                                                      ),
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: CoresApp.amarelo
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                origem == 'personalizado'
                                                    ? 'Meu'
                                                    : 'Global',
                                                style: const TextStyle(
                                                  color: CoresApp.amarelo,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _adicionarExercicio(Map<String, dynamic> exercicio) async {
    if (_uid == null || _treinoId == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('utilizadores')
        .doc(_uid)
        .collection('treinos')
        .doc(_treinoId)
        .collection('exercicios')
        .get();

    await _exercicioServico.adicionarExercicioAoTreino(
      uid: _uid!,
      treinoId: _treinoId!,
      exercicioId: (exercicio['id'] ?? '').toString(),
      nome: (exercicio['nome'] ?? '').toString(),
      grupoMuscular: (exercicio['grupoMuscular'] ?? '').toString(),
      ordem: snap.docs.length + 1,
      pontosBase: ((exercicio['pontosBase'] ?? 0) as num).toInt(),
      metBase: ((exercicio['metBase'] ?? 3.5) as num).toDouble(),
      personalizado: exercicio['personalizado'] == true,
    );
  }

  Future<void> _abrirAdicionarSerie(String exercicioTreinoId) async {
    if (_uid == null || _treinoId == null) return;

    final resultado = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return const _DialogSerie(
          titulo: 'Adicionar série',
          botao: 'Adicionar',
        );
      },
    );

    if (resultado == null) return;

    try {
      await _exercicioServico.adicionarSerie(
        uid: _uid!,
        treinoId: _treinoId!,
        exercicioTreinoId: exercicioTreinoId,
        reps: resultado['reps'] as int,
        carga: resultado['carga'] as double,
      );
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _abrirOpcoesSerie({
    required String exercicioTreinoId,
    required List<Map<String, dynamic>> series,
    required int index,
  }) async {
    final escolha = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: CoresApp.fundo,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Série',
                    style: TextStyle(
                      color: CoresApp.amarelo,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.edit, color: CoresApp.amarelo),
                  title: const Text(
                    'Editar série',
                    style: TextStyle(
                      color: CoresApp.texto,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, 'editar'),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Remover série',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, 'remover'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (escolha == 'editar') {
      await _editarSerie(
        exercicioTreinoId: exercicioTreinoId,
        series: series,
        index: index,
      );
    }

    if (escolha == 'remover') {
      await _removerSerie(
        exercicioTreinoId: exercicioTreinoId,
        series: series,
        index: index,
      );
    }
  }

  Future<void> _editarSerie({
    required String exercicioTreinoId,
    required List<Map<String, dynamic>> series,
    required int index,
  }) async {
    if (_uid == null || _treinoId == null) return;

    final serie = series[index];

    final tipo = (serie['tipo'] ?? 'reps').toString();

    final resultado = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        if (tipo == 'tempo' || tipo == 'segundos') {
          return _DialogTempoSerie(
            titulo: 'Editar tempo',
            botao: 'Guardar',
            tipo: tipo,
            minutosIniciais: (serie['minutos'] ?? '').toString(),
            segundosIniciais: (serie['segundos'] ?? '').toString(),
          );
        }

        return _DialogSerie(
          titulo: 'Editar série',
          botao: 'Guardar',
          cargaInicial: (serie['carga'] ?? '').toString(),
          repsInicial: (serie['reps'] ?? '').toString(),
        );
      },
    );

    if (resultado == null) return;

    final novasSeries = List<Map<String, dynamic>>.from(series);

    if (tipo == 'tempo' || tipo == 'segundos') {
      novasSeries[index] = {
        ...novasSeries[index],
        'minutos': resultado['minutos'] as int,
        'segundos': resultado['segundos'] as int,
        'tipo': tipo,
        'carga': 0.0,
      };
    } else {
      novasSeries[index] = {
        ...novasSeries[index],
        'reps': resultado['reps'] as int,
        'carga': resultado['carga'] as double,
      };
    }

    try {
      await _exercicioServico.atualizarSeries(
        uid: _uid!,
        treinoId: _treinoId!,
        exercicioTreinoId: exercicioTreinoId,
        series: novasSeries,
      );
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _removerSerie({
    required String exercicioTreinoId,
    required List<Map<String, dynamic>> series,
    required int index,
  }) async {
    if (_uid == null || _treinoId == null) return;

    final confirmar = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              backgroundColor: CoresApp.fundo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: CoresApp.amarelo.withValues(alpha: 0.25),
                ),
              ),
              title: const Text(
                'Remover série?',
                style: TextStyle(
                  color: CoresApp.amarelo,
                  fontWeight: FontWeight.w900,
                ),
              ),
              content: const Text(
                'Esta série será removida do exercício.',
                style: TextStyle(color: CoresApp.texto),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: CoresApp.textoFraco),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(
                    'Remover',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmar) return;

    final novasSeries = List<Map<String, dynamic>>.from(series);
    novasSeries.removeAt(index);

    try {
      await _exercicioServico.atualizarSeries(
        uid: _uid!,
        treinoId: _treinoId!,
        exercicioTreinoId: exercicioTreinoId,
        series: novasSeries,
      );
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _removerExercicio(String exercicioTreinoId) async {
    if (_uid == null || _treinoId == null) return;

    final confirmar = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              backgroundColor: CoresApp.fundo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: CoresApp.amarelo.withValues(alpha: 0.25),
                ),
              ),
              title: const Text(
                'Remover exercício?',
                style: TextStyle(
                  color: CoresApp.amarelo,
                  fontWeight: FontWeight.w900,
                ),
              ),
              content: const Text(
                'O exercício e todas as séries dele serão removidos deste treino.',
                style: TextStyle(color: CoresApp.texto),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: CoresApp.textoFraco),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(
                    'Remover',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmar) return;

    try {
      await _exercicioServico.removerExercicio(
        uid: _uid!,
        treinoId: _treinoId!,
        exercicioTreinoId: exercicioTreinoId,
      );
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _finalizarTreino() async {
  if (_uid == null || _treinoId == null || _finalizando) return;

  try {
    final exerciciosSnap = await FirebaseFirestore.instance
        .collection('utilizadores')
        .doc(_uid)
        .collection('treinos')
        .doc(_treinoId)
        .collection('exercicios')
        .get();

    if (exerciciosSnap.docs.isEmpty) {
      _mostrarErro('Adiciona pelo menos 1 exercício antes de finalizar.');
      return;
    }

    int totalSeries = 0;

    for (final doc in exerciciosSnap.docs) {
      final data = doc.data();
      final series = List<Map<String, dynamic>>.from(data['series'] ?? []);

      totalSeries += series.length;
    }

    if (totalSeries == 0) {
      _mostrarErro('Adiciona pelo menos 1 série antes de finalizar.');
      return;
    }

    setState(() => _finalizando = true);

    _timer?.cancel();

    final resumo = await _treinoServico.finalizarTreino(
      uid: _uid!,
      treinoId: _treinoId!,
      duracaoSegundos: _segundos,
    );

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TreinoResumoTela(
          duracaoSegundos: resumo['duracaoSegundos'] as int,
          calorias: resumo['calorias'] as double,
          pontosTotais: resumo['pontosTotais'] as int,
          totalExercicios: resumo['totalExercicios'] as int,
          totalSeries: resumo['totalSeries'] as int,
          gruposMusculares: List<String>.from(resumo['gruposMusculares']),
        ),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    _mostrarErro(e.toString().replaceFirst('Exception: ', ''));

    setState(() => _finalizando = false);
  }
}

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: CoresApp.erro,
      ),
    );
  }

  String _textoBonito(String texto) {
    if (texto.trim().isEmpty) return '';

    return texto
        .replaceAll('_', ' ')
        .split(' ')
        .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_finalizando,
      child: Scaffold(
        backgroundColor: CoresApp.fundo,
        body: _carregando
            ? const Center(
                child: CircularProgressIndicator(color: CoresApp.amarelo),
              )
            : SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: CoresApp.amarelo,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              _tempoFormatado(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: CoresApp.amarelo,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _abrirAdicionarExercicio,
                            icon: const Icon(
                              Icons.add,
                              color: CoresApp.amarelo,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: _streamExercicios(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Text(
                                  'Erro ao carregar exercícios: ${snapshot.error}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: CoresApp.erro,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            );
                          }

                          if (snapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: CoresApp.amarelo,
                              ),
                            );
                          }

                          final docs = snapshot.data?.docs ?? [];

                          if (docs.isEmpty) {
                            return Center(
                              child: Text(
                                'Adiciona o primeiro exercício.',
                                style: TextStyle(
                                  color: CoresApp.textoFraco
                                      .withValues(alpha: 0.9),
                                  fontSize: 15,
                                ),
                              ),
                            );
                          }

                          return ListView(
                            padding: const EdgeInsets.fromLTRB(14, 8, 14, 100),
                            children: docs.map((doc) {
                              final data = doc.data();
                              final nome = (data['nome'] ?? '').toString();
                              final series = List<Map<String, dynamic>>.from(
                                data['series'] ?? [],
                              );

                              return _CardExercicio(
                                nome: nome,
                                series: series,
                                aoAdicionarSerie: () {
                                  _abrirAdicionarSerie(doc.id);
                                },
                                aoRemoverExercicio: () {
                                  _removerExercicio(doc.id);
                                },
                                aoTocarSerie: (index) {
                                  _abrirOpcoesSerie(
                                    exercicioTreinoId: doc.id,
                                    series: series,
                                    index: index,
                                  );
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                      child: BotaoGl(
                        texto: _finalizando
                            ? 'A FINALIZAR...'
                            : 'FINALIZAR TREINO',
                        carregando: _finalizando,
                        aoClicar: _finalizarTreino,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _CardExercicio extends StatelessWidget {
  const _CardExercicio({
    required this.nome,
    required this.series,
    required this.aoAdicionarSerie,
    required this.aoRemoverExercicio,
    required this.aoTocarSerie,
  });

  final String nome;
  final List<Map<String, dynamic>> series;
  final VoidCallback aoAdicionarSerie;
  final VoidCallback aoRemoverExercicio;
  final ValueChanged<int> aoTocarSerie;

  @override
  Widget build(BuildContext context) {

    final bool exercicioTempo =
    series.isNotEmpty &&
    (series.first['tipo'] == 'tempo' ||
     series.first['tipo'] == 'segundos');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.22),
          width: 1.2,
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
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  nome,
                  style: const TextStyle(
                    color: CoresApp.amarelo,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
              IconButton(
                onPressed: aoRemoverExercicio,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              SizedBox(
                width: 38,
                child: Text(
                  'SET',
                  style: TextStyle(
                    color: CoresApp.textoFraco,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: 8),
              SizedBox(
                width: 72,
                child: Text(
                  'KG',
                  style: TextStyle(
                    color: CoresApp.textoFraco,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: 8),
              SizedBox(
                width: 56,
                child: Text(
                  'TEMPO/REPS',
                  style: TextStyle(
                    color: CoresApp.textoFraco,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (series.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Sem séries ainda.',
                style: TextStyle(
                  color: CoresApp.textoFraco.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
            ),
          ...series.asMap().entries.map((entry) {
            final index = entry.key;
            final serie = entry.value;

            return _LinhaSerie(
              numero: ((serie['numero'] ?? index + 1) as num).toInt(),
              carga: serie['carga'],
              reps: serie['reps'],
              minutos: serie['minutos'],
              segundos: serie['segundos'],
              tipo: serie['tipo'],
              aoTocar: () => aoTocarSerie(index),
            );
          }),
          const SizedBox(height: 6),
          if (!exercicioTempo)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
              onPressed: aoAdicionarSerie,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: CoresApp.amarelo.withValues(alpha: 0.75),
                  width: 1.2,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'ADICIONAR SÉRIE',
                style: TextStyle(
                  color: CoresApp.amarelo,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaSerie extends StatelessWidget {
  const _LinhaSerie({
    required this.numero,
    required this.carga,
    required this.reps,
    required this.aoTocar,
    required this.minutos,
    required this.segundos,
    required this.tipo,
  });

  final int numero;
  final dynamic carga;
  final dynamic reps;
  final dynamic minutos;
  final dynamic segundos;
  final String? tipo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    Widget celula(String texto, {double largura = 56}) {
      
      return Container(
        width: largura,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF050505),
          borderRadius: BorderRadius.circular(8),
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

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            celula('$numero', largura: 38),
            const SizedBox(width: 8),
            tipo == 'tempo' || tipo == 'segundos'
            ? celula('-', largura: 72)
            : celula('${carga ?? '-'}', largura: 72),
            const SizedBox(width: 8),
            celula(
              tipo == 'tempo' || tipo == 'segundos'
                ? '${minutos ?? 0}m ${segundos ?? 0}s'
                : '${reps ?? '-'}',
              largura: 70,
            ),
            const Spacer(),
            const Icon(
              Icons.more_horiz,
              color: CoresApp.amarelo,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogSerie extends StatefulWidget {
  const _DialogSerie({
    required this.titulo,
    required this.botao,
    this.cargaInicial = '',
    this.repsInicial = '',
  });

  final String titulo;
  final String botao;
  final String cargaInicial;
  final String repsInicial;

  @override
  State<_DialogSerie> createState() => _DialogSerieState();
}

class _DialogSerieState extends State<_DialogSerie> {
  late final TextEditingController _cargaController;
  late final TextEditingController _repsController;

  String? _erroCarga;
  String? _erroReps;

  @override
  void initState() {
    super.initState();
    _cargaController = TextEditingController(text: widget.cargaInicial);
    _repsController = TextEditingController(text: widget.repsInicial);
  }

  @override
  void dispose() {
    _cargaController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _guardar() {
    final cargaTexto = _cargaController.text.trim().replaceAll(',', '.');
    final repsTexto = _repsController.text.trim();

    final carga = double.tryParse(cargaTexto);
    final reps = int.tryParse(repsTexto);

    setState(() {
      _erroCarga = null;
      _erroReps = null;

      if (cargaTexto.isEmpty) {
        _erroCarga = 'Indica a carga.';
      } else if (carga == null) {
        _erroCarga = 'Carga inválida.';
      } else if (carga < 0 || carga > 1000) {
        _erroCarga = 'Carga entre 0 e 100 kg.';
      }

      if (repsTexto.isEmpty) {
        _erroReps = 'Indica as repetições.';
      } else if (reps == null) {
        _erroReps = 'Repetições inválidas.';
      } else if (reps < 1 || reps > 500) {
        _erroReps = 'Repetições entre 1 e 500.';
      }
    });

    if (_erroCarga != null || _erroReps != null) return;

    Navigator.pop(context, {
      'carga': carga!,
      'reps': reps!,
    });
    
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: CoresApp.fundo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: CoresApp.amarelo.withValues(alpha: 0.25),
        ),
      ),
      title: Text(
        widget.titulo,
        style: const TextStyle(
          color: CoresApp.amarelo,
          fontWeight: FontWeight.w900,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _cargaController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
              LengthLimitingTextInputFormatter(6),
            ],
            style: const TextStyle(color: CoresApp.texto),
            decoration: InputDecoration(
              hintText: 'Carga (kg)',
              hintStyle: const TextStyle(color: CoresApp.textoFraco),
              errorText: _erroCarga,
              errorStyle: const TextStyle(color: CoresApp.erro),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _repsController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            style: const TextStyle(color: CoresApp.texto),
            decoration: InputDecoration(
              hintText: 'Repetições',
              hintStyle: const TextStyle(color: CoresApp.textoFraco),
              errorText: _erroReps,
              errorStyle: const TextStyle(color: CoresApp.erro),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: CoresApp.textoFraco),
          ),
        ),
        TextButton(
          onPressed: _guardar,
          child: Text(
            widget.botao,
            style: const TextStyle(
              color: CoresApp.amarelo,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogTempoSerie extends StatefulWidget {
  const _DialogTempoSerie({
    required this.titulo,
    required this.botao,
    required this.tipo,
    this.minutosIniciais = '',
    this.segundosIniciais = '',
  });

  final String titulo;
  final String botao;
  final String tipo;
  final String minutosIniciais;
  final String segundosIniciais;
  @override
  State<_DialogTempoSerie> createState() => _DialogTempoSerieState();
}

class _DialogTempoSerieState extends State<_DialogTempoSerie> {
  late final TextEditingController _minutosController;
  late final TextEditingController _segundosController;

  String? _erroDuracao;

  @override
void initState() {
  super.initState();

  _minutosController = TextEditingController(
    text: widget.minutosIniciais,
  );

  _segundosController = TextEditingController(
    text: widget.segundosIniciais,
  );
}

@override
void dispose() {
  _minutosController.dispose();
  _segundosController.dispose();
  super.dispose();
}

void _guardar() {
  final minutosTexto = _minutosController.text.trim();
  final segundosTexto = _segundosController.text.trim();

  final minutos = int.tryParse(minutosTexto.isEmpty ? '0' : minutosTexto);
  final segundos = int.tryParse(segundosTexto.isEmpty ? '0' : segundosTexto);

  setState(() {
    _erroDuracao = null;

    if (minutos == null || segundos == null) {
      _erroDuracao = 'Tempo inválido.';
    } else if (minutos < 0 || minutos > 999) {
      _erroDuracao = 'Minutos entre 0 e 999.';
    } else if (segundos < 0 || segundos > 59) {
      _erroDuracao = 'Segundos entre 0 e 59.';
    } else if (minutos == 0 && segundos == 0) {
      _erroDuracao = 'Indica um tempo maior que zero.';
    }
  });

  if (_erroDuracao != null) return;

  Navigator.pop(context, {
    'minutos': minutos!,
    'segundos': segundos!,
  });
  
}

  @override
  Widget build(BuildContext context) {
    final unidade = widget.tipo == 'tempo' ? 'minutos' : 'segundos';

    return AlertDialog(
      backgroundColor: CoresApp.fundo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: CoresApp.amarelo.withValues(alpha: 0.25),
        ),
      ),
      title: Text(
        widget.titulo,
        style: const TextStyle(
          color: CoresApp.amarelo,
          fontWeight: FontWeight.w900,
        ),
      ),
      content: Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    TextField(
      controller: _minutosController,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      style: const TextStyle(color: CoresApp.texto),
      decoration: InputDecoration(
        hintText: 'Minutos',
        hintStyle: const TextStyle(color: CoresApp.textoFraco),
        errorText: _erroDuracao,
        errorStyle: const TextStyle(color: CoresApp.erro),
      ),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _segundosController,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(2),
      ],
      style: const TextStyle(color: CoresApp.texto),
      decoration: const InputDecoration(
        hintText: 'Segundos',
        hintStyle: TextStyle(color: CoresApp.textoFraco),
      ),
    ),
  ],
),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: CoresApp.textoFraco),
          ),
        ),
        TextButton(
          onPressed: _guardar,
          child: Text(
            widget.botao,
            style: const TextStyle(
              color: CoresApp.amarelo,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
  
}

class _ChipFiltro extends StatelessWidget {
  const _ChipFiltro({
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
              ? CoresApp.amarelo.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: ativo
                ? CoresApp.amarelo
                : CoresApp.amarelo.withValues(alpha: 0.4),
            width: 1.1,
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: ativo
                ? CoresApp.amarelo
                : CoresApp.amarelo.withValues(alpha: 0.78),
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}