import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../compartilhado/widgets/botao_gl.dart';
import '../../../compartilhado/widgets/campo_texto_gl.dart';
import '../../../rotas.dart';
import '../../../tema/cores_app.dart';
import '../servicos/aluno_firestore_servico.dart';

class CompletarPerfilAlunoTela extends StatefulWidget {
  const CompletarPerfilAlunoTela({super.key});

  @override
  State<CompletarPerfilAlunoTela> createState() =>
      _CompletarPerfilAlunoTelaState();
}

class _CompletarPerfilAlunoTelaState extends State<CompletarPerfilAlunoTela> {
  final _formKey = GlobalKey<FormState>();
  final _alunoServico = AlunoFirestoreServico();

  final _pesoController = TextEditingController();
  final _alturaController = TextEditingController();

  String? _sexo;
  String? _objetivo;
  DateTime? _dataNascimento;

  bool _carregando = false;

  final List<String> _sexos = const [
    'masculino',
    'feminino',
    'outro',
  ];

  final List<String> _objetivos = const [
    'perder peso',
    'ganhar massa muscular',
    'manter forma',
    'melhorar resistência',
    'aumentar força',
  ];

  @override
  void dispose() {
    _pesoController.dispose();
    _alturaController.dispose();
    super.dispose();
  }

  double? _parseDouble(String valor) {
    return double.tryParse(valor.trim().replaceAll(',', '.'));
  }

  int _idade(DateTime nascimento) {
    final hoje = DateTime.now();
    var idade = hoje.year - nascimento.year;

    final aindaNaoFezAnos = hoje.month < nascimento.month ||
        (hoje.month == nascimento.month && hoje.day < nascimento.day);

    if (aindaNaoFezAnos) idade--;

    return idade;
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year.toString();

    return '$dia/$mes/$ano';
  }

  String? _validarPeso(String? valor) {
    final peso = _parseDouble(valor ?? '');

    if (peso == null) return 'Indica um peso válido.';
    if (peso < 25 || peso > 350) return 'Peso fora do intervalo esperado.';

    return null;
  }

  String? _validarAltura(String? valor) {
    final altura = _parseDouble(valor ?? '');

    if (altura == null) return 'Indica uma altura válida.';
    if (altura < 1.0 || altura > 2.5) {
      return 'A altura deve estar em metros. Ex: 1.75';
    }

    return null;
  }

  Future<void> _escolherDataNascimento() async {
    final agora = DateTime.now();

    final data = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1920),
      lastDate: DateTime(agora.year - 10, agora.month, agora.day),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: CoresApp.amarelo,
              onPrimary: Colors.black,
              surface: Color(0xFF050505),
              onSurface: CoresApp.texto,
            ),
          ),
          child: child!,
        );
      },
    );

    if (data == null) return;

    setState(() {
      _dataNascimento = data;
    });
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();

    final valido = _formKey.currentState?.validate() ?? false;
    if (!valido || _carregando) return;

    if (_sexo == null) {
      _mostrarErro('Escolhe o sexo.');
      return;
    }

    if (_objetivo == null) {
      _mostrarErro('Escolhe o objetivo.');
      return;
    }

    if (_dataNascimento == null) {
      _mostrarErro('Escolhe a data de nascimento.');
      return;
    }

    if (_idade(_dataNascimento!) < 10) {
      _mostrarErro('A idade mínima é 10 anos.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _mostrarErro('Sessão expirada. Entra novamente.');
      return;
    }

    final peso = _parseDouble(_pesoController.text)!;
    final altura = _parseDouble(_alturaController.text)!;
    final imc = peso / (altura * altura);

    setState(() => _carregando = true);

    try {
      await _alunoServico.guardarPerfilFisico(
        uid: user.uid,
        peso: peso,
        altura: altura,
        imc: imc,
        sexo: _sexo!,
        objetivo: _objetivo!,
        dataNascimento: _dataNascimento!,
      );

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        RotasApp.inicio,
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (!mounted) return;
      setState(() => _carregando = false);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Perfil físico',
                    style: TextStyle(
                      color: CoresApp.amarelo,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Estes dados ajudam a calcular calorias, evolução e desempenho.',
                    style: TextStyle(
                      color: CoresApp.textoFraco.withValues(alpha: 0.9),
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                CampoTextoGl(
                  controlador: _pesoController,
                  texto: 'Peso (kg)',
                  icone: Icons.monitor_weight_outlined,
                  tipoTeclado: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validador: _validarPeso,
                ),
                const SizedBox(height: 14),
                CampoTextoGl(
                  controlador: _alturaController,
                  texto: 'Altura (m)',
                  icone: Icons.height,
                  tipoTeclado: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validador: _validarAltura,
                ),
                const SizedBox(height: 18),
                _CaixaSelecao(
                  titulo: 'Sexo',
                  valor: _sexo,
                  itens: _sexos,
                  aoMudar: (valor) {
                    setState(() => _sexo = valor);
                  },
                ),
                const SizedBox(height: 14),
                _CaixaSelecao(
                  titulo: 'Objetivo',
                  valor: _objetivo,
                  itens: _objetivos,
                  aoMudar: (valor) {
                    setState(() => _objetivo = valor);
                  },
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: _carregando ? null : _escolherDataNascimento,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 17,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: CoresApp.amarelo.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: CoresApp.amarelo,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _dataNascimento == null
                                ? 'Data de nascimento'
                                : _formatarData(_dataNascimento!),
                            style: TextStyle(
                              color: _dataNascimento == null
                                  ? CoresApp.textoFraco
                                  : CoresApp.texto,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: CoresApp.amarelo,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                BotaoGl(
                  texto: 'GUARDAR PERFIL',
                  carregando: _carregando,
                  aoClicar: _guardar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CaixaSelecao extends StatelessWidget {
  const _CaixaSelecao({
    required this.titulo,
    required this.valor,
    required this.itens,
    required this.aoMudar,
  });

  final String titulo;
  final String? valor;
  final List<String> itens;
  final ValueChanged<String?> aoMudar;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: valor,
      dropdownColor: Colors.black,
      style: const TextStyle(color: CoresApp.texto),
      decoration: InputDecoration(
        labelText: titulo,
        labelStyle: const TextStyle(color: CoresApp.textoFraco),
        filled: true,
        fillColor: Colors.black,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: CoresApp.amarelo.withValues(alpha: 0.25),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: CoresApp.amarelo,
            width: 1.4,
          ),
        ),
      ),
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: CoresApp.amarelo,
      ),
      items: itens.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: aoMudar,
    );
  }
}