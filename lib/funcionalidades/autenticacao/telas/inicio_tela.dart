import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../rotas.dart';
import '../../../tema/cores_app.dart';
import '../../treinos/servicos/ranking_firestore_servico.dart';

class InicioTela extends StatefulWidget {
  const InicioTela({super.key});

  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> {
  final RankingFirestoreServico _rankingServico = RankingFirestoreServico();

  bool _carregando = true;
  int _tabAtual = 0;

  final _tabs = const ['Gráfico Corporal', 'Ginásios', 'Histórico', 'Estatísticas'];

  Map<String, dynamic> _rankingGeral = {};
  Map<String, dynamic> _rankingPeito = {};
  Map<String, dynamic> _rankingCostas = {};
  Map<String, dynamic> _rankingOmbros = {};

  @override
  void initState() {
    super.initState();
    _carregarRanking();
  }

  Future<void> _carregarRanking() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await _rankingServico.inicializarRankingSeNaoExistir(user.uid);
      final ranking = await _rankingServico.obterRanking(user.uid);

      if (!mounted) return;

      setState(() {
        _rankingGeral = Map<String, dynamic>.from(ranking?['geral'] ?? {});
        _rankingPeito = Map<String, dynamic>.from(ranking?['peito'] ?? {});
        _rankingCostas = Map<String, dynamic>.from(ranking?['costas'] ?? {});
        _rankingOmbros = Map<String, dynamic>.from(ranking?['ombros'] ?? {});
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _carregando = false);
    }
  }

  String _nivel(Map<String, dynamic> ranking) {
    return (ranking['nivel'] ?? 'bronze 4').toString().toUpperCase();
  }

  int _pontos(Map<String, dynamic> ranking) {
    return ((ranking['pontos'] ?? 0) as num).toInt();
  }

  void _mudarTab(int index) {
    if (index == 1) {
      Navigator.pushNamed(context, RotasApp.ginasios);
      return;
    }

    if (index == 2) {
      Navigator.pushNamed(context, RotasApp.historicoTreinos);
      return;
    }

    if (index == 3) {
      Navigator.pushNamed(context, RotasApp.estatisticas);
      return;
    }

    setState(() => _tabAtual = index);
  }

  Future<void> _iniciarTreino() async {
    await Navigator.pushNamed(context, RotasApp.escolherTipoTreino);
    await _carregarRanking();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: RefreshIndicator(
          color: CoresApp.amarelo,
          backgroundColor: Colors.black,
          onRefresh: _carregarRanking,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _carregando ? '...' : _nivel(_rankingGeral),
                      style: const TextStyle(
                        color: CoresApp.amarelo,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.nightlight_round,
                        color: CoresApp.amarelo,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pushNamed(context, RotasApp.perfil);
                      },
                      icon: const Icon(
                        Icons.person_outline,
                        color: CoresApp.amarelo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _TabsInicio(
                  tabs: _tabs,
                  atual: _tabAtual,
                  aoMudar: _mudarTab,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Gráfico Corporal',
                  style: TextStyle(
                    color: CoresApp.amarelo,
                    fontWeight: FontWeight.w900,
                    fontSize: 26,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${_pontos(_rankingGeral)} pts',
                  style: TextStyle(
                    color: CoresApp.textoFraco.withValues(alpha: 0.95),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 170,
                  child: Image.asset(
                    'assets/bodygraph.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.accessibility_new,
                            color: CoresApp.amarelo.withValues(alpha: 0.85),
                            size: 120,
                          ),
                          const SizedBox(width: 26),
                          Icon(
                            Icons.accessibility_new,
                            color: CoresApp.amarelo.withValues(alpha: 0.85),
                            size: 120,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _iniciarTreino,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CoresApp.amarelo,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Iniciar novo treino',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Ranking Muscular',
                  style: TextStyle(
                    color: CoresApp.amarelo,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 12),
                _RankingCard(
                  titulo: 'Peito',
                  nivel: _carregando ? '...' : _nivel(_rankingPeito),
                  pontos: _carregando ? '' : '${_pontos(_rankingPeito)} pts',
                  icone: Icons.shield,
                ),
                const SizedBox(height: 10),
                _RankingCard(
                  titulo: 'Costas',
                  nivel: _carregando ? '...' : _nivel(_rankingCostas),
                  pontos: _carregando ? '' : '${_pontos(_rankingCostas)} pts',
                  icone: Icons.fitness_center,
                ),
                const SizedBox(height: 10),
                _RankingCard(
                  titulo: 'Ombros',
                  nivel: _carregando ? '...' : _nivel(_rankingOmbros),
                  pontos: _carregando ? '' : '${_pontos(_rankingOmbros)} pts',
                  icone: Icons.fitness_center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabsInicio extends StatelessWidget {
  const _TabsInicio({
    required this.tabs,
    required this.atual,
    required this.aoMudar,
  });

  final List<String> tabs;
  final int atual;
  final ValueChanged<int> aoMudar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selecionado = index == atual;

          return GestureDetector(
            onTap: () => aoMudar(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: selecionado
                    ? CoresApp.amarelo.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selecionado
                      ? CoresApp.amarelo
                      : CoresApp.amarelo.withValues(alpha: 0.45),
                  width: 1.1,
                ),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: selecionado
                      ? CoresApp.amarelo
                      : CoresApp.amarelo.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RankingCard extends StatelessWidget {
  const _RankingCard({
    required this.titulo,
    required this.nivel,
    required this.pontos,
    required this.icone,
  });

  final String titulo;
  final String nivel;
  final String pontos;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.72),
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: CoresApp.amarelo.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: CoresApp.amarelo.withValues(alpha: 0.55),
              ),
            ),
            child: Icon(
              icone,
              color: CoresApp.amarelo,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: CoresApp.texto,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  nivel,
                  style: const TextStyle(
                    color: CoresApp.amarelo,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.4,
                  ),
                ),
                if (pontos.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    pontos,
                    style: TextStyle(
                      color: CoresApp.textoFraco.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(
            Icons.keyboard_arrow_up,
            color: CoresApp.amarelo.withValues(alpha: 0.75),
          ),
        ],
      ),
    );
  }
}