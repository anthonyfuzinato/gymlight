import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../compartilhado/widgets/botao_gl.dart';
import '../../../compartilhado/widgets/campo_texto_gl.dart';
import '../../../rotas.dart';
import '../../../tema/cores_app.dart';
import '../servicos/registro_servico.dart';

class RegistroTela extends StatefulWidget {
  const RegistroTela({super.key});

  @override
  State<RegistroTela> createState() => _RegistroTelaState();
}

class _RegistroTelaState extends State<RegistroTela> {
  final _formKey = GlobalKey<FormState>();
  final _registroServico = RegistroServico();

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _nifController = TextEditingController();
  final _moradaController = TextEditingController();
  final _codigoPostalController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  bool _carregando = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _nifController.dispose();
    _moradaController.dispose();
    _codigoPostalController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  bool _emailValido(String email) {
    return RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
        .hasMatch(email);
  }

  bool _codigoPostalValido(String valor) {
    return RegExp(r'^[0-9]{4}-[0-9]{3}$').hasMatch(valor);
  }

  bool _senhaValida(String senha) {
    return RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{6,}$').hasMatch(senha);
  }

  bool _nifValido(String nif) {
    if (!RegExp(r'^[0-9]{9}$').hasMatch(nif)) return false;

    final digitos = nif.split('').map(int.parse).toList();
    final primeiro = digitos.first;

    if (![1, 2, 3, 5, 6, 8, 9].contains(primeiro)) return false;

    var soma = 0;
    for (var i = 0; i < 8; i++) {
      soma += digitos[i] * (9 - i);
    }

    final resto = soma % 11;
    final controlo = resto < 2 ? 0 : 11 - resto;

    return controlo == digitos[8];
  }

  Future<void> _criarConta() async {
    FocusScope.of(context).unfocus();

    if (_carregando) return;

    final valido = _formKey.currentState?.validate() ?? false;
    if (!valido) return;

    setState(() => _carregando = true);

    try {
      await _registroServico.criarConta(
        nome: _nomeController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        nif: _nifController.text.trim(),
        morada: _moradaController.text.trim(),
        codigoPostal: _codigoPostalController.text.trim(),
        senha: _senhaController.text,
      );

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        RotasApp.completarPerfilAluno,
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;

      final mensagem = e.toString().replaceFirst('Exception: ', '').trim();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mensagem.isEmpty ? 'Não foi possível criar a conta.' : mensagem,
          ),
          backgroundColor: CoresApp.erro,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  String? _validarNome(String? valor) {
    final nome = (valor ?? '').trim();

    if (nome.isEmpty) return 'Indica o nome.';
    if (nome.length < 3) return 'O nome está demasiado curto.';

    final regex = RegExp(r"^[A-Za-zÀ-ÿ]+(?:[ '-][A-Za-zÀ-ÿ]+)+$");
    if (!regex.hasMatch(nome)) {
      return 'Indica nome e apelido válidos.';
    }

    return null;
  }

  String? _validarEmail(String? valor) {
    final email = (valor ?? '').trim();

    if (email.isEmpty) return 'Indica o email.';
    if (!_emailValido(email)) return 'Email inválido.';

    return null;
  }

  String? _validarNif(String? valor) {
    final nif = (valor ?? '').trim();

    if (nif.isEmpty) return 'Indica o NIF.';

    final regex = RegExp(r'^[0-9]{9}$');
    if (!regex.hasMatch(nif)) return 'O NIF deve ter 9 dígitos.';

    if (!_nifValido(nif)) return 'NIF inválido.';

    return null;
  }

  String? _validarMorada(String? valor) {
    final morada = (valor ?? '').trim();

    if (morada.isEmpty) return 'Indica a morada.';
    if (morada.length < 5) return 'A morada está demasiado curta.';

    final regex = RegExp(r'^[A-Za-zÀ-ÿ0-9\s.,ºª\-\/]+$');
    if (!regex.hasMatch(morada)) return 'A morada tem caracteres inválidos.';

    return null;
  }

  String? _validarCodigoPostal(String? valor) {
    final codigo = (valor ?? '').trim();

    if (codigo.isEmpty) return 'Indica o código postal.';
    if (!_codigoPostalValido(codigo)) return 'Usa o formato 0000-000.';

    return null;
  }

  String? _validarSenha(String? valor) {
    final senha = valor ?? '';

    if (senha.isEmpty) return 'Indica a palavra-passe.';

    if (!_senhaValida(senha)) {
      return 'Usa 6+ caracteres com letras e números.';
    }

    return null;
  }

  String? _validarConfirmarSenha(String? valor) {
    final confirmar = valor ?? '';

    if (confirmar.isEmpty) return 'Confirma a palavra-passe.';

    if (confirmar != _senhaController.text) {
      return 'As palavras-passe não coincidem.';
    }

    return null;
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
                Row(
                  children: [
                    IconButton(
                      onPressed:
                          _carregando ? null : () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: CoresApp.amarelo,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Criar conta',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: CoresApp.amarelo,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 18),
                _TituloSecao('Dados da conta'),
                const SizedBox(height: 12),
                CampoTextoGl(
                  controlador: _nomeController,
                  texto: 'Nome completo',
                  icone: Icons.person_outline,
                  tipoCapitalizacao: TextCapitalization.words,
                  validador: _validarNome,
                ),
                const SizedBox(height: 14),
                CampoTextoGl(
                  controlador: _emailController,
                  texto: 'Email',
                  icone: Icons.email_outlined,
                  tipoTeclado: TextInputType.emailAddress,
                  validador: _validarEmail,
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  ],
                ),
                const SizedBox(height: 14),
                CampoTextoGl(
                  controlador: _nifController,
                  texto: 'NIF',
                  icone: Icons.badge_outlined,
                  tipoTeclado: TextInputType.number,
                  validador: _validarNif,
                  inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(9),
                ],
                ),
                const SizedBox(height: 22),
                _TituloSecao('Morada'),
                const SizedBox(height: 12),
                CampoTextoGl(
                  controlador: _moradaController,
                  texto: 'Morada',
                  icone: Icons.home_outlined,
                  tipoCapitalizacao: TextCapitalization.words,
                  validador: _validarMorada,
                ),
                const SizedBox(height: 14),
                CampoTextoGl(
                  controlador: _codigoPostalController,
                  texto: 'Código postal',
                  icone: Icons.location_on_outlined,
                  tipoTeclado: TextInputType.number,
                  validador: _validarCodigoPostal,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(7),
                    _CodigoPostalFormatter(),
                  ],
                ),
                const SizedBox(height: 22),
                _TituloSecao('Segurança'),
                const SizedBox(height: 12),
                CampoTextoGl(
                  controlador: _senhaController,
                  texto: 'Palavra-passe',
                  icone: Icons.lock_outline,
                  oculto: true,
                  validador: _validarSenha,
                ),
                const SizedBox(height: 14),
                CampoTextoGl(
                  controlador: _confirmarSenhaController,
                  texto: 'Confirmar palavra-passe',
                  icone: Icons.lock_reset_outlined,
                  oculto: true,
                  validador: _validarConfirmarSenha,
                ),
                const SizedBox(height: 26),
                BotaoGl(
                  texto: 'CRIAR CONTA',
                  carregando: _carregando,
                  aoClicar: _criarConta,
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: _carregando ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Já tens conta? Entrar',
                    style: TextStyle(
                      color: CoresApp.amarelo,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TituloSecao extends StatelessWidget {
  const _TituloSecao(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        texto,
        style: TextStyle(
          color: CoresApp.textoFraco.withValues(alpha: 0.95),
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CodigoPostalFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    var texto = digitos;

    if (digitos.length > 4) {
      texto = '${digitos.substring(0, 4)}-${digitos.substring(4)}';
    }

    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}