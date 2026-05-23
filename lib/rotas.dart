import 'package:flutter/material.dart';

import 'funcionalidades/autenticacao/telas/login_tela.dart';
import 'funcionalidades/autenticacao/telas/registro_tela.dart';
import 'funcionalidades/autenticacao/telas/completar_perfil_aluno_tela.dart';
import 'funcionalidades/autenticacao/telas/inicio_tela.dart';
import 'funcionalidades/autenticacao/telas/perfil_tela.dart';

import 'funcionalidades/ginasios/telas/ginasios_tela.dart';

import 'funcionalidades/treinos/telas/treino_ativo_tela.dart';
import 'funcionalidades/treinos/telas/historico_treinos_tela.dart';
import 'funcionalidades/treinos/telas/estatisticas_tela.dart';
import 'funcionalidades/treinos/telas/detalhe_treino_tela.dart';
import 'funcionalidades/autenticacao/telas/editar_perfil_tela.dart';
import 'funcionalidades/treinos/telas/escolher_tipo_treino_tela.dart';
import 'funcionalidades/treinos/telas/treinos_predefinidos_tela.dart';

class RotasApp {
  static const String login = '/login';
  static const String registro = '/registro';
  static const String completarPerfilAluno = '/completar-perfil-aluno';
  static const String inicio = '/inicio';
  static const String perfil = '/perfil';
  static const String ginasios = '/ginasios';
  static const String treinoAtivo = '/treino-ativo';
  static const String historicoTreinos = '/historico-treinos';
  static const String estatisticas = '/estatisticas';
  static const String detalheTreino = '/detalhe-treino';
  static const String editarPerfil = '/editar-perfil';
  static const String escolherTipoTreino = '/escolher-tipo-treino';
  static const String treinosPredefinidos = '/treinos-predefinidos';

  static Map<String, WidgetBuilder> rotas = {
    login: (_) => const LoginTela(),
    registro: (_) => const RegistroTela(),
    completarPerfilAluno: (_) => const CompletarPerfilAlunoTela(),
    inicio: (_) => const InicioTela(),
    perfil: (_) => const PerfilTela(),
    ginasios: (_) => const GinasiosTela(),
    treinoAtivo: (_) => const TreinoAtivoTela(),
    historicoTreinos: (_) => const HistoricoTreinosTela(),
    estatisticas: (_) => const EstatisticasTela(),
    detalheTreino: (_) => const DetalheTreinoTela(),
    editarPerfil: (_) => const EditarPerfilTela(),
    escolherTipoTreino: (_) => const EscolherTipoTreinoTela(),
    treinosPredefinidos: (_) => const TreinosPredefinidosTela(),
  };
}