import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../tema/cores_app.dart';
import '../servicos/google_places_servico.dart';
import '../servicos/localizacao_servico.dart';

class GinasiosTela extends StatefulWidget {
  const GinasiosTela({super.key});

  @override
  State<GinasiosTela> createState() => _GinasiosTelaState();
}

class _GinasiosTelaState extends State<GinasiosTela> {
  final _localizacaoServico = LocalizacaoServico();
  final _placesServico = GooglePlacesServico();

  bool _carregando = true;
  String? _erro;
  List<Map<String, dynamic>> _ginasios = [];

  String _ordenacao = 'relevancia';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    if (!mounted) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final pos = await _localizacaoServico.obterLocalizacaoAtual();

      final lista = await _placesServico.buscarGinasiosProximos(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );

      if (!mounted) return;

      setState(() {
        _ginasios = lista;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erro = e.toString().replaceFirst('Exception: ', '');
        _carregando = false;
      });
    }
  }

  List<Map<String, dynamic>> _ordenar() {
    final lista = List<Map<String, dynamic>>.from(_ginasios);

    if (_ordenacao == 'distancia') {
      lista.sort((a, b) {
        final da = ((a['distanciaKm'] ?? 999) as num).toDouble();
        final db = ((b['distanciaKm'] ?? 999) as num).toDouble();
        return da.compareTo(db);
      });
    }

    if (_ordenacao == 'rating') {
      lista.sort((a, b) {
        final ra = ((a['rating'] ?? 0) as num).toDouble();
        final rb = ((b['rating'] ?? 0) as num).toDouble();
        return rb.compareTo(ra);
      });
    }

    if (_ordenacao == 'relevancia') {
      lista.sort((a, b) {
        final sa = ((a['score'] ?? 0) as num).toDouble();
        final sb = ((b['score'] ?? 0) as num).toDouble();
        return sb.compareTo(sa);
      });
    }

    return lista;
  }

  Future<void> _abrirMaps(Map<String, dynamic> g) async {
    final url = _placesServico.criarUrlMaps(
      nome: (g['nome'] ?? '').toString(),
      latitude: ((g['latitude'] ?? 0) as num).toDouble(),
      longitude: ((g['longitude'] ?? 0) as num).toDouble(),
    );

    final abriu = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!abriu && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível abrir o Maps.'),
          backgroundColor: CoresApp.erro,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = _ordenar();

    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: Column(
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
                const Text(
                  'Ginásios',
                  style: TextStyle(
                    color: CoresApp.amarelo,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _carregando ? null : _carregar,
                  icon: const Icon(
                    Icons.refresh,
                    color: CoresApp.amarelo,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _chip('Relevância', 'relevancia'),
                _chip('Distância', 'distancia'),
                _chip('Rating', 'rating'),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _carregando
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: CoresApp.amarelo,
                      ),
                    )
                  : _erro != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Text(
                              _erro!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                        )
                      : lista.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum ginásio encontrado por perto.',
                                style: TextStyle(
                                  color: CoresApp.textoFraco,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 18),
                              itemCount: lista.length,
                              itemBuilder: (_, i) {
                                final g = lista[i];

                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: CoresApp.amarelo.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (g['nome'] ?? '').toString(),
                                        style: const TextStyle(
                                          color: CoresApp.amarelo,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        (g['morada'] ?? 'Morada indisponível')
                                            .toString(),
                                        style: const TextStyle(
                                          color: CoresApp.textoFraco,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Text(
                                            '⭐ ${g['rating']}',
                                            style: const TextStyle(
                                              color: CoresApp.texto,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            '📍 ${((g['distanciaKm'] ?? 0) as num).toDouble().toStringAsFixed(1)} km',
                                            style: const TextStyle(
                                              color: CoresApp.textoFraco,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      OutlinedButton(
                                        onPressed: () => _abrirMaps(g),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: CoresApp.amarelo,
                                          side: BorderSide(
                                            color: CoresApp.amarelo.withValues(
                                              alpha: 0.75,
                                            ),
                                          ),
                                        ),
                                        child: const Text('Abrir no Maps'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String texto, String valor) {
    final ativo = _ordenacao == valor;

    return GestureDetector(
      onTap: () {
        if (!mounted) return;
        setState(() => _ordenacao = valor);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CoresApp.amarelo),
          color: ativo
              ? CoresApp.amarelo.withValues(alpha: 0.2)
              : Colors.transparent,
        ),
        child: Text(
          texto,
          style: const TextStyle(
            color: CoresApp.amarelo,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}