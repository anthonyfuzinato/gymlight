import 'package:flutter/material.dart';

import '../../../rotas.dart';
import '../../../tema/cores_app.dart';

class TreinoResumoTela extends StatelessWidget {
  const TreinoResumoTela({
    super.key,
    required this.duracaoSegundos,
    required this.calorias,
    required this.pontosTotais,
    required this.totalExercicios,
    required this.totalSeries,
    required this.gruposMusculares,
  });

  final int duracaoSegundos;
  final double calorias;
  final int pontosTotais;
  final int totalExercicios;
  final int totalSeries;
  final List<String> gruposMusculares;

  String _duracao() {
    final horas = duracaoSegundos ~/ 3600;
    final minutos = (duracaoSegundos % 3600) ~/ 60;
    final segundos = duracaoSegundos % 60;

    if (horas > 0) {
      return '${horas.toString().padLeft(2, '0')}:'
          '${minutos.toString().padLeft(2, '0')}:'
          '${segundos.toString().padLeft(2, '0')}';
    }

    return '${minutos.toString().padLeft(2, '0')}:'
        '${segundos.toString().padLeft(2, '0')}';
  }

  String _frase() {
    if (pontosTotais >= 300) {
      return 'Sessão forte. O ranking vai sentir este treino.';
    }

    if (pontosTotais >= 150) {
      return 'Bom treino. Mantém este ritmo e a evolução aparece.';
    }

    return 'Treino guardado. Consistência também soma pontos.';
  }

  String _textoBonito(String texto) {
    return texto
        .replaceAll('_', ' ')
        .split(' ')
        .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  void _voltarHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      RotasApp.inicio,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: CoresApp.amarelo.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: CoresApp.amarelo.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                              border: Border.all(color: CoresApp.amarelo),
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: CoresApp.amarelo,
                              size: 36,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Treino concluído',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: CoresApp.texto,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _frase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: CoresApp.textoFraco.withValues(alpha: 0.9),
                              fontSize: 14,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: CoresApp.amarelo,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              '+$pontosTotais pontos',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Resumo da sessão',
                      style: TextStyle(
                        color: CoresApp.amarelo,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ResumoCard(
                            titulo: 'Duração',
                            valor: _duracao(),
                            icone: Icons.timer_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ResumoCard(
                            titulo: 'Calorias',
                            valor: '${calorias.toStringAsFixed(1)} kcal',
                            icone: Icons.local_fire_department_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ResumoCard(
                            titulo: 'Exercícios',
                            valor: '$totalExercicios',
                            icone: Icons.fitness_center,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ResumoCard(
                            titulo: 'Séries',
                            valor: '$totalSeries',
                            icone: Icons.format_list_numbered,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: CoresApp.amarelo.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Músculos trabalhados',
                            style: TextStyle(
                              color: CoresApp.amarelo,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (gruposMusculares.isEmpty)
                            Text(
                              'Nenhum grupo identificado.',
                              style: TextStyle(
                                color:
                                    CoresApp.textoFraco.withValues(alpha: 0.9),
                              ),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: gruposMusculares.map((grupo) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: CoresApp.amarelo
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: CoresApp.amarelo
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: Text(
                                    _textoBonito(grupo),
                                    style: const TextStyle(
                                      color: CoresApp.amarelo,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => _voltarHome(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CoresApp.amarelo,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'VOLTAR PARA HOME',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumoCard extends StatelessWidget {
  const _ResumoCard({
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.45),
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
          const SizedBox(height: 12),
          Text(
            titulo,
            style: TextStyle(
              color: CoresApp.textoFraco.withValues(alpha: 0.9),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            valor,
            style: const TextStyle(
              color: CoresApp.texto,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}