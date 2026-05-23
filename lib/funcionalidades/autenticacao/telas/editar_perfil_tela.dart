import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../tema/cores_app.dart';

class EditarPerfilTela extends StatefulWidget {
  const EditarPerfilTela({super.key});

  @override
  State<EditarPerfilTela> createState() => _EditarPerfilTelaState();
}

class _EditarPerfilTelaState extends State<EditarPerfilTela> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _nifController = TextEditingController();
  final _moradaController = TextEditingController();
  final _codigoPostalController = TextEditingController();

  final _pesoController = TextEditingController();
  final _alturaController = TextEditingController();

  String? _sexo;
  String? _objetivo;
  DateTime? _dataNascimento;

  bool _carregando = true;
  bool _guardando = false;

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  final List<String> _sexos = const [
    'Masculino',
    'Feminino',
    'Outro',
  ];

  final List<String> _objetivos = const [
    'Perder peso',
    'Ganhar massa muscular',
    'Manter forma',
    'Melhorar resistência',
    'Aumentar força',
  ];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _nifController.dispose();
    _moradaController.dispose();
    _codigoPostalController.dispose();
    _pesoController.dispose();
    _alturaController.dispose();
    super.dispose();
  }

  Future<void> _carregarDados() async {
    final user = _auth.currentUser;

    if (user == null) {
      if (!mounted) return;
      Navigator.pop(context);
      return;
    }

    final utilizadorDoc =
        await _db.collection('utilizadores').doc(user.uid).get();
    final alunoDoc = await _db.collection('alunos').doc(user.uid).get();

    final utilizador = utilizadorDoc.data() ?? {};
    final aluno = alunoDoc.data() ?? {};

    _nomeController.text = (utilizador['nome'] ?? '').toString();
    _nifController.text = (utilizador['nif'] ?? '').toString();
    _moradaController.text = (utilizador['morada'] ?? '').toString();
    _codigoPostalController.text =
        (utilizador['codigoPostal'] ?? '').toString();

    _pesoController.text = _numeroTexto(aluno['peso']);
    _alturaController.text = _numeroTexto(aluno['altura']);

    _sexo = _normalizarOpcao(aluno['sexo'], _sexos);
    _objetivo = _normalizarOpcao(aluno['objetivo'], _objetivos);

    final nascimento = aluno['dataNascimento'];
    if (nascimento is Timestamp) {
      _dataNascimento = nascimento.toDate();
    }

    if (!mounted) return;

    setState(() {
      _carregando = false;
    });
  }

  String _numeroTexto(dynamic valor) {
    if (valor == null) return '';

    if (valor is num) {
      if (valor % 1 == 0) return valor.toInt().toString();

      return valor
          .toStringAsFixed(2)
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }

    return valor.toString();
  }

  String? _normalizarOpcao(dynamic valor, List<String> opcoes) {
    final texto = (valor ?? '').toString().trim().toLowerCase();

    for (final opcao in opcoes) {
      if (opcao.toLowerCase() == texto) return opcao;
    }

    return null;
  }

  double? _double(String texto) {
    return double.tryParse(texto.trim().replaceAll(',', '.'));
  }

  String? _validarNome(String? valor) {
    final nome = (valor ?? '').trim();

    if (nome.isEmpty) return 'Indica o nome.';
    if (nome.length < 3) return 'Nome demasiado curto.';

    final regex = RegExp(r"^[A-Za-zÀ-ÿ]+(?:[ '-][A-Za-zÀ-ÿ]+)+$");

    if (!regex.hasMatch(nome)) {
      return 'Indica nome e apelido válidos.';
    }

    return null;
  }

  String? _validarMorada(String? valor) {
    final morada = (valor ?? '').trim();

    if (morada.isEmpty) return 'Indica a morada.';
    if (morada.length < 5) return 'Morada demasiado curta.';

    final regex = RegExp(r'^[A-Za-zÀ-ÿ0-9\s.,ºª\-\/]+$');

    if (!regex.hasMatch(morada)) {
      return 'A morada tem caracteres inválidos.';
    }

    return null;
  }

  String? _validarCodigoPostal(String? valor) {
    final codigo = (valor ?? '').trim();

    if (codigo.isEmpty) return 'Indica o código postal.';

    final regex = RegExp(r'^[0-9]{4}-[0-9]{3}$');

    if (!regex.hasMatch(codigo)) {
      return 'Usa o formato 0000-000.';
    }

    return null;
  }

  String? _validarPeso(String? valor) {
    final texto = (valor ?? '').trim().replaceAll(',', '.');

    if (texto.isEmpty) return 'Indica o peso.';

    final regex = RegExp(r'^[0-9]{2,3}(\.[0-9]{1,2})?$');

    if (!regex.hasMatch(texto)) {
      return 'Peso inválido.';
    }

    final peso = double.tryParse(texto);

    if (peso == null || peso < 25 || peso > 350) {
      return 'Peso fora do intervalo esperado.';
    }

    return null;
  }

  String? _validarAltura(String? valor) {
    final texto = (valor ?? '').trim().replaceAll(',', '.');

    if (texto.isEmpty) return 'Indica a altura.';

    final regex = RegExp(r'^[1-2](\.[0-9]{1,2})?$');

    if (!regex.hasMatch(texto)) {
      return 'Altura inválida.';
    }

    final altura = double.tryParse(texto);

    if (altura == null || altura < 1 || altura > 2.5) {
      return 'Usa metros. Ex: 1.74';
    }

    return null;
  }

  double _calcularImc(double peso, double altura) {
    return peso / (altura * altura);
  }

  Future<void> _escolherDataNascimento() async {
    final agora = DateTime.now();

    final data = await showDatePicker(
      context: context,
      initialDate: _dataNascimento ?? DateTime(2000),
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

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();

    if (_guardando) return;

    final valido = _formKey.currentState?.validate() ?? false;
    if (!valido) return;

    if (_sexo == null) {
      _erro('Escolhe o sexo.');
      return;
    }

    if (_objetivo == null) {
      _erro('Escolhe o objetivo.');
      return;
    }

    if (_dataNascimento == null) {
      _erro('Escolhe a data de nascimento.');
      return;
    }

    final user = _auth.currentUser;
    if (user == null) {
      _erro('Sessão expirada.');
      return;
    }

    final peso = _double(_pesoController.text)!;
    final altura = _double(_alturaController.text)!;
    final imc = _calcularImc(peso, altura);

    setState(() {
      _guardando = true;
    });

    try {
      final batch = _db.batch();

      final utilizadorRef = _db.collection('utilizadores').doc(user.uid);
      final alunoRef = _db.collection('alunos').doc(user.uid);

      batch.set(
        utilizadorRef,
        {
          'nome': _nomeController.text.trim(),
          'morada': _moradaController.text.trim(),
          'codigoPostal': _codigoPostalController.text.trim(),
          'atualizadoEm': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        alunoRef,
        {
          'peso': peso,
          'altura': altura,
          'imc': imc,
          'sexo': _sexo,
          'objetivo': _objetivo,
          'dataNascimento': Timestamp.fromDate(_dataNascimento!),
          'perfilCompleto': true,
          'atualizadoEm': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await batch.commit();

      await user.updateDisplayName(_nomeController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil atualizado.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _erro(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  void _erro(String mensagem) {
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
        child: _carregando
            ? const Center(
                child: CircularProgressIndicator(color: CoresApp.amarelo),
              )
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed:
                              _guardando ? null : () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: CoresApp.amarelo,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Editar perfil',
                          style: TextStyle(
                            color: CoresApp.amarelo,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _SecaoFormulario(
                      titulo: 'Dados da Conta',
                      icone: Icons.badge_outlined,
                      children: [
                        _CampoEditar(
                          controller: _nomeController,
                          label: 'Nome',
                          icon: Icons.person_outline,
                          validator: _validarNome,
                          textCapitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 12),
                        _CampoEditar(
                          controller: _nifController,
                          label: 'NIF',
                          icon: Icons.numbers,
                          validator: (_) => null,
                          enabled: false,
                        ),
                        const SizedBox(height: 12),
                        _CampoEditar(
                          controller: _moradaController,
                          label: 'Morada',
                          icon: Icons.home_outlined,
                          validator: _validarMorada,
                          textCapitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 12),
                        _CampoEditar(
                          controller: _codigoPostalController,
                          label: 'Código Postal',
                          icon: Icons.location_city_outlined,
                          keyboardType: TextInputType.number,
                          validator: _validarCodigoPostal,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(7),
                            _CodigoPostalFormatter(),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _SecaoFormulario(
                      titulo: 'Dados do Aluno',
                      icone: Icons.fitness_center,
                      children: [
                        _CampoEditar(
                          controller: _pesoController,
                          label: 'Peso (kg)',
                          icon: Icons.monitor_weight_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _validarPeso,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9,.]'),
                            ),
                            LengthLimitingTextInputFormatter(6),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _CampoEditar(
                          controller: _alturaController,
                          label: 'Altura (m)',
                          icon: Icons.height,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _validarAltura,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9,.]'),
                            ),
                            LengthLimitingTextInputFormatter(4),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _DropdownEditar(
                          label: 'Sexo',
                          valor: _sexo,
                          opcoes: _sexos,
                          icon: Icons.wc,
                          aoMudar: (valor) {
                            setState(() => _sexo = valor);
                          },
                        ),
                        const SizedBox(height: 12),
                        _DropdownEditar(
                          label: 'Objetivo',
                          valor: _objetivo,
                          opcoes: _objetivos,
                          icon: Icons.flag_outlined,
                          aoMudar: (valor) {
                            setState(() => _objetivo = valor);
                          },
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: _guardando ? null : _escolherDataNascimento,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF050505),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: CoresApp.amarelo.withValues(alpha: 0.24),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  color: CoresApp.amarelo,
                                  size: 20,
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Text(
                                    _dataNascimento == null
                                        ? 'Data de nascimento'
                                        : _formatarData(_dataNascimento!),
                                    style: TextStyle(
                                      color: _dataNascimento == null
                                          ? CoresApp.textoFraco
                                          : CoresApp.texto,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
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
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: _guardando ? null : _guardar,
                        icon: _guardando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          _guardando
                              ? 'A guardar...'
                              : 'Guardar alterações',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CoresApp.amarelo,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          disabledBackgroundColor:
                              CoresApp.amarelo.withValues(alpha: 0.55),
                          disabledForegroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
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

class _SecaoFormulario extends StatelessWidget {
  const _SecaoFormulario({
    required this.titulo,
    required this.icone,
    required this.children,
  });

  final String titulo;
  final IconData icone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.72),
          width: 1.1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                icone,
                color: CoresApp.amarelo,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: CoresApp.amarelo,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _CampoEditar extends StatelessWidget {
  const _CampoEditar({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.keyboardType,
    this.enabled = true,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: enabled,
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      style: TextStyle(
        color: enabled
            ? CoresApp.texto
            : CoresApp.textoFraco.withValues(alpha: 0.75),
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: CoresApp.textoFraco),
        prefixIcon: Icon(
          icon,
          color: enabled
              ? CoresApp.amarelo
              : CoresApp.amarelo.withValues(alpha: 0.45),
          size: 20,
        ),
        filled: true,
        fillColor: const Color(0xFF050505),
        errorStyle: const TextStyle(
          color: Colors.redAccent,
          fontWeight: FontWeight.w700,
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: CoresApp.amarelo.withValues(alpha: 0.12),
          ),
        ),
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
            width: 1.2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

class _DropdownEditar extends StatelessWidget {
  const _DropdownEditar({
    required this.label,
    required this.valor,
    required this.opcoes,
    required this.icon,
    required this.aoMudar,
  });

  final String label;
  final String? valor;
  final List<String> opcoes;
  final IconData icon;
  final ValueChanged<String?> aoMudar;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: valor,
      dropdownColor: Colors.black,
      style: const TextStyle(
        color: CoresApp.texto,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: CoresApp.textoFraco),
        prefixIcon: Icon(
          icon,
          color: CoresApp.amarelo,
          size: 20,
        ),
        filled: true,
        fillColor: const Color(0xFF050505),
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
            width: 1.2,
          ),
        ),
      ),
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: CoresApp.amarelo,
      ),
      items: opcoes.map((opcao) {
        return DropdownMenuItem<String>(
          value: opcao,
          child: Text(opcao),
        );
      }).toList(),
      onChanged: aoMudar,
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