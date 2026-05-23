import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../rotas.dart';
import '../../../tema/cores_app.dart';

class PerfilTela extends StatefulWidget {
  const PerfilTela({super.key});

  @override
  State<PerfilTela> createState() => _PerfilTelaState();
}

class _PerfilTelaState extends State<PerfilTela> {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  final _picker = ImagePicker();

  bool _aEnviarFoto = false;

  User? get _user => _auth.currentUser;

  Future<void> _escolherFoto(ImageSource source) async {
  final user = _user;
  if (user == null || _aEnviarFoto) return;

  try {
    final imagem = await _picker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 900,
    );

    if (imagem == null) return;

    setState(() => _aEnviarFoto = true);

    final pasta = await getApplicationDocumentsDirectory();
    final destino = File('${pasta.path}/foto_perfil_${user.uid}.jpg');

    final ficheiro = File(imagem.path);
    await ficheiro.copy(destino.path);

    await _db.collection('utilizadores').doc(user.uid).set({
      'fotoLocal': destino.path,
      'atualizadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
        backgroundColor: CoresApp.erro,
      ),
    );
  } finally {
    if (mounted) {
      setState(() => _aEnviarFoto = false);
    }
  }
}

  Future<void> _abrirOpcoesFoto() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: CoresApp.fundo,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Foto de perfil',
                    style: TextStyle(
                      color: CoresApp.amarelo,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: CoresApp.amarelo,
                  ),
                  title: const Text(
                    'Escolher da galeria',
                    style: TextStyle(color: CoresApp.texto),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _escolherFoto(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: CoresApp.amarelo,
                  ),
                  title: const Text(
                    'Tirar foto',
                    style: TextStyle(color: CoresApp.texto),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _escolherFoto(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _terminarSessao() async {
    await _auth.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      RotasApp.login,
      (_) => false,
    );
  }

  String _texto(dynamic valor) {
    final texto = (valor ?? '').toString().trim();
    return texto.isEmpty ? '-' : texto;
  }

  String _dataNascimento(dynamic valor) {
    if (valor is Timestamp) {
      final d = valor.toDate();
      return '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';
    }

    return '-';
  }

  String _numero(dynamic valor, {String sufixo = ''}) {
    if (valor == null) return '-';

    if (valor is num) {
      final texto = valor % 1 == 0 ? valor.toInt().toString() : valor.toStringAsFixed(2);
      return '$texto$sufixo';
    }

    return '$valor$sufixo';
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    if (user == null) {
      return const Scaffold(
        backgroundColor: CoresApp.fundo,
        body: Center(
          child: Text(
            'Sessão expirada.',
            style: TextStyle(color: CoresApp.texto),
          ),
        ),
      );
    }

    final userStream = _db.collection('utilizadores').doc(user.uid).snapshots();
    final alunoStream = _db.collection('alunos').doc(user.uid).snapshots();

    return Scaffold(
      backgroundColor: CoresApp.fundo,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: userStream,
          builder: (context, userSnap) {
            final userData = userSnap.data?.data() ?? {};

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: alunoStream,
              builder: (context, alunoSnap) {
                final alunoData = alunoSnap.data?.data() ?? {};

                final nome = _texto(userData['nome']);
                final email = _texto(userData['emailReal'] ?? user.email);
                final fotoLocal = _texto(userData['fotoLocal']);

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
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
                          'Meu Perfil',
                          style: TextStyle(
                            color: CoresApp.amarelo,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: GestureDetector(
                        onTap: _abrirOpcoesFoto,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: CoresApp.amarelo,
                                  width: 2,
                                ),
                              ),
                              child: ClipOval(
                                child: fotoLocal == '-' || !File(fotoLocal).existsSync()
                                ? const Icon(
                                    Icons.person,
                                    color: CoresApp.amarelo,
                                    size: 54,
                                  )
                                : Image.file(
                                    File(fotoLocal),
                                    fit: BoxFit.cover,
                                  ),
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: CoresApp.amarelo,
                                shape: BoxShape.circle,
                              ),
                              child: _aEnviarFoto
                                  ? const Padding(
                                      padding: EdgeInsets.all(7),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.black,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.edit,
                                      size: 17,
                                      color: Colors.black,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        nome,
                        style: const TextStyle(
                          color: CoresApp.amarelo,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        email,
                        style: TextStyle(
                          color: CoresApp.textoFraco.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _CaixaPerfil(
                      titulo: 'Dados da Conta',
                      icone: Icons.badge_outlined,
                      linhas: [
                        _LinhaPerfil('Nome', nome),
                        _LinhaPerfil('Email', email),
                        _LinhaPerfil('NIF', _texto(userData['nif'])),
                        _LinhaPerfil('Morada', _texto(userData['morada'])),
                        _LinhaPerfil(
                          'Código Postal',
                          _texto(userData['codigoPostal']),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _CaixaPerfil(
                      titulo: 'Dados do Aluno',
                      icone: Icons.fitness_center,
                      linhas: [
                        _LinhaPerfil('Peso', _numero(alunoData['peso'], sufixo: ' kg')),
                        _LinhaPerfil('Altura', _numero(alunoData['altura'], sufixo: ' m')),
                        _LinhaPerfil('IMC', _numero(alunoData['imc'])),
                        _LinhaPerfil('Sexo', _texto(alunoData['sexo'])),
                        _LinhaPerfil('Objetivo', _texto(alunoData['objetivo'])),
                        _LinhaPerfil(
                          'Nascimento',
                          _dataNascimento(alunoData['dataNascimento']),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {
                            Navigator.pushNamed(context, RotasApp.editarPerfil);
                          },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Editar perfil'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CoresApp.amarelo,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _terminarSessao,
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text('Terminar sessão'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _CaixaPerfil extends StatelessWidget {
  const _CaixaPerfil({
    required this.titulo,
    required this.icone,
    required this.linhas,
  });

  final String titulo;
  final IconData icone;
  final List<_LinhaPerfil> linhas;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: CoresApp.amarelo.withValues(alpha: 0.75),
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
          ...linhas.map(
            (linha) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      linha.label,
                      style: TextStyle(
                        color: CoresApp.textoFraco.withValues(alpha: 0.95),
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      linha.valor,
                      style: const TextStyle(
                        color: CoresApp.texto,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaPerfil {
  const _LinhaPerfil(this.label, this.valor);

  final String label;
  final String valor;
}