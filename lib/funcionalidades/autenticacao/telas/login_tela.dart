import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../rotas.dart';
import '../../../tema/cores_app.dart';
import '../servicos/login_servico.dart';

class LoginTela extends StatefulWidget {
  const LoginTela({super.key});

  @override
  State<LoginTela> createState() => _LoginTelaState();
}

class _LoginTelaState extends State<LoginTela> {
  final _formKey = GlobalKey<FormState>();
  final _loginServico = LoginServico();

  final _nifController = TextEditingController();
  final _senhaController = TextEditingController();

  bool _carregando = false;
  bool _aRecuperar = false;

  @override
  void dispose() {
    _nifController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  bool _nifValido(String nif) {
    if (!RegExp(r'^[0-9]{9}$').hasMatch(nif)) return false;

    final d = nif.split('').map(int.parse).toList();

    final soma = d[0] * 9 +
        d[1] * 8 +
        d[2] * 7 +
        d[3] * 6 +
        d[4] * 5 +
        d[5] * 4 +
        d[6] * 3 +
        d[7] * 2;

    final resto = soma % 11;
    final controlo = resto < 2 ? 0 : 11 - resto;

    return controlo == d[8];
  }

  String? _validarNif(String? valor) {
    final nif = (valor ?? '').trim();

    if (nif.isEmpty) return 'Indica o NIF.';

    final regex = RegExp(r'^[0-9]{9}$');
    if (!regex.hasMatch(nif)) return 'O NIF deve ter 9 dígitos.';

    if (!_nifValido(nif)) return 'NIF inválido.';

    return null;
  }

  String? _validarSenha(String? valor) {
    final senha = valor ?? '';

    if (senha.trim().isEmpty) return 'Indica a palavra-passe.';

    final regex = RegExp(r'^.{6,}$');
    if (!regex.hasMatch(senha)) {
      return 'A palavra-passe deve ter pelo menos 6 caracteres.';
    }

    return null;
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();

    if (_carregando) return;

    final valido = _formKey.currentState?.validate() ?? false;
    if (!valido) return;

    setState(() => _carregando = true);

    try {
      await _loginServico.entrarComNif(
        nif: _nifController.text.trim(),
        senha: _senhaController.text,
      );

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        RotasApp.inicio,
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;

      final mensagem = e.toString().replaceFirst('Exception: ', '').trim();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mensagem.isEmpty ? 'Não foi possível iniciar sessão.' : mensagem,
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

  Future<void> _recuperarSenha() async {
    if (_aRecuperar || _carregando) return;

    final nifController = TextEditingController(text: _nifController.text);

    final nif = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: CoresApp.fundo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: CoresApp.amarelo.withValues(alpha: 0.35),
            ),
          ),
          title: const Text(
            'Recuperar palavra-passe',
            style: TextStyle(
              color: CoresApp.amarelo,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: TextField(
            controller: nifController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
            style: const TextStyle(
              color: CoresApp.texto,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: 'Introduz o teu NIF',
              hintStyle: const TextStyle(color: CoresApp.textoFraco),
              filled: true,
              fillColor: const Color(0xFF050505),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: CoresApp.amarelo.withValues(alpha: 0.25),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: CoresApp.amarelo),
              ),
            ),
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
              onPressed: () {
                Navigator.pop(context, nifController.text.trim());
              },
              child: const Text(
                'Enviar',
                style: TextStyle(
                  color: CoresApp.amarelo,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        );
      },
    );

    nifController.dispose();

    if (nif == null) return;

    final erroNif = _validarNif(nif);
    if (erroNif != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(erroNif),
          backgroundColor: CoresApp.erro,
        ),
      );
      return;
    }

    setState(() => _aRecuperar = true);

    try {
      await _loginServico.recuperarPassePorNif(nif: nif);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Foi enviado um email para redefinir a palavra-passe.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final mensagem = e.toString().replaceFirst('Exception: ', '').trim();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mensagem.isEmpty
                ? 'Não foi possível enviar o email de recuperação.'
                : mensagem,
          ),
          backgroundColor: CoresApp.erro,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _aRecuperar = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(52, 18, 52, 30),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Image.asset(
                    'assets/logo.png',
                    width: 192,
                    height: 192,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'GYM LIGHT',
                    style: TextStyle(
                      color: CoresApp.amarelo,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 31),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'INICIAR SESSÃO',
                      style: TextStyle(
                        color: CoresApp.amarelo,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _CampoLogin(
                    controller: _nifController,
                    hint: 'NIF',
                    keyboardType: TextInputType.number,
                    validator: _validarNif,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CampoLogin(
                    controller: _senhaController,
                    hint: 'Palavra-passe',
                    obscureText: true,
                    validator: _validarSenha,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _carregando ? null : _entrar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CoresApp.amarelo,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor:
                            CoresApp.amarelo.withValues(alpha: 0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      child: _carregando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : const Text(
                              'INICIAR SESSÃO',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: (_carregando || _aRecuperar)
                        ? null
                        : _recuperarSenha,
                    child: Text(
                      _aRecuperar
                          ? 'A enviar email...'
                          : 'Esqueceu-se da palavra-passe?',
                      style: TextStyle(
                        color: CoresApp.textoFraco.withValues(alpha: 0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Não tem uma conta? ',
                        style: TextStyle(
                          color: CoresApp.textoFraco.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      GestureDetector(
                        onTap: _carregando
                            ? null
                            : () {
                                Navigator.pushNamed(
                                  context,
                                  RotasApp.registro,
                                );
                              },
                        child: const Text(
                          'Registar',
                          style: TextStyle(
                            color: CoresApp.amarelo,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CampoLogin extends StatelessWidget {
  const _CampoLogin({
    required this.controller,
    required this.hint,
    required this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String hint;
  final String? Function(String?) validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        style: const TextStyle(
          color: CoresApp.texto,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: CoresApp.textoFraco.withValues(alpha: 0.9),
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 0,
          ),
          filled: true,
          fillColor: const Color(0xFF050505),
          errorStyle: const TextStyle(
            height: 0,
            fontSize: 0,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(
              color: CoresApp.amarelo,
              width: 1.1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(
              color: CoresApp.amarelo,
              width: 1.3,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(
              color: Colors.redAccent,
              width: 1.1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(
              color: Colors.redAccent,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}