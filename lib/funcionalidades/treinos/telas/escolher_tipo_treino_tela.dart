import 'package:flutter/material.dart';

import '../../../rotas.dart';
import '../../../tema/cores_app.dart';

class EscolherTipoTreinoTela extends StatelessWidget {
  const EscolherTipoTreinoTela({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    'Novo treino',
                    style: TextStyle(
                      color: CoresApp.amarelo,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'Como queres começar?',
                style: TextStyle(
                  color: CoresApp.amarelo,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Podes criar o teu treino do zero ou escolher um treino predefinido de acordo com o teu objetivo.',
                style: TextStyle(
                  color: CoresApp.textoFraco.withValues(alpha: 0.9),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),

              _OpcaoTreino(
                titulo: 'Criar treino manualmente',
                descricao: 'Adiciona exercícios e séries por conta própria.',
                icone: Icons.edit_note,
                aoClicar: () {
                  Navigator.pushNamed(context, RotasApp.treinoAtivo);
                },
              ),

              const SizedBox(height: 14),

              _OpcaoTreino(
                titulo: 'Usar treino predefinido',
                descricao: 'Escolhe um treino sugerido para o teu objetivo.',
                icone: Icons.auto_awesome,
                aoClicar: () {
                  Navigator.pushNamed(context, RotasApp.treinosPredefinidos);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpcaoTreino extends StatelessWidget {
  const _OpcaoTreino({
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.aoClicar,
  });

  final String titulo;
  final String descricao;
  final IconData icone;
  final VoidCallback aoClicar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: aoClicar,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: CoresApp.amarelo.withValues(alpha: 0.65),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: CoresApp.amarelo.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: CoresApp.amarelo.withValues(alpha: 0.45),
                ),
              ),
              child: Icon(
                icone,
                color: CoresApp.amarelo,
                size: 25,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: CoresApp.texto,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    descricao,
                    style: TextStyle(
                      color: CoresApp.textoFraco.withValues(alpha: 0.9),
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: CoresApp.amarelo,
            ),
          ],
        ),
      ),
    );
  }
}