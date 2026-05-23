class RegrasRanking {
  static final List<Map<String, dynamic>> niveis = [
    {'nome': 'bronze 4', 'min': 0},
    {'nome': 'bronze 3', 'min': 150},
    {'nome': 'bronze 2', 'min': 400},
    {'nome': 'bronze 1', 'min': 700},
    {'nome': 'prata 4', 'min': 1100},
    {'nome': 'prata 3', 'min': 1600},
    {'nome': 'prata 2', 'min': 2200},
    {'nome': 'prata 1', 'min': 3000},
    {'nome': 'ouro 4', 'min': 4000},
    {'nome': 'ouro 3', 'min': 5200},
    {'nome': 'ouro 2', 'min': 6600},
    {'nome': 'ouro 1', 'min': 8200},
    {'nome': 'platina 3', 'min': 10000},
    {'nome': 'platina 2', 'min': 12200},
    {'nome': 'platina 1', 'min': 14800},
    {'nome': 'diamante 2', 'min': 18000},
    {'nome': 'diamante 1', 'min': 22000},
    {'nome': 'supremo', 'min': 27000},
  ];

  static Map<String, dynamic> calcularRanking(int pontos) {
    var atual = niveis.first;
    Map<String, dynamic>? proximo;

    for (var i = 0; i < niveis.length; i++) {
      if (pontos >= niveis[i]['min']) {
        atual = niveis[i];
        proximo = i + 1 < niveis.length ? niveis[i + 1] : null;
      }
    }

    final minAtual = atual['min'] as int;
    final minProximo = proximo == null ? minAtual : proximo['min'] as int;
    final distancia = minProximo - minAtual;
    final progresso = proximo == null || distancia == 0
        ? 1.0
        : ((pontos - minAtual) / distancia).clamp(0.0, 1.0);

    return {
      'pontos': pontos,
      'nivel': atual['nome'],
      'proximoNivel': proximo?['nome'],
      'faltamParaProximoNivel': proximo == null ? 0 : minProximo - pontos,
      'progresso': progresso,
    };
  }

  static Map<String, dynamic> rankingInicial() {
    final grupos = [
      'geral',
      'peito',
      'costas',
      'ombros',
      'biceps',
      'triceps',
      'quadriceps',
      'posterior_coxa',
      'gluteos',
      'panturrilhas',
      'abdomen',
      'antebraco',
    ];

    return {
      for (final grupo in grupos) grupo: calcularRanking(0),
    };
  }

  static int calcularPontosSerie({
    required int pontosBase,
    required int reps,
    required double carga,
  }) {
    final bonusReps = reps ~/ 2;
    final bonusCarga = carga ~/ 10;
    return pontosBase + bonusReps + bonusCarga.toInt();
  }
}