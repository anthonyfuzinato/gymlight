import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../tema/cores_app.dart';

class CampoTextoGl extends StatelessWidget {
  const CampoTextoGl({
    super.key,
    required this.controlador,
    required this.texto,
    required this.icone,
    this.oculto = false,
    this.tipoTeclado,
    this.validador,
    this.inputFormatters,
    this.tipoCapitalizacao = TextCapitalization.none,
  });

  final TextEditingController controlador;
  final String texto;
  final IconData icone;
  final bool oculto;
  final TextInputType? tipoTeclado;
  final String? Function(String?)? validador;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization tipoCapitalizacao;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      obscureText: oculto,
      keyboardType: tipoTeclado,
      validator: validador,
      inputFormatters: inputFormatters,
      textCapitalization: tipoCapitalizacao,
      style: const TextStyle(
        color: CoresApp.texto,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: texto,
        labelStyle: const TextStyle(color: CoresApp.textoFraco),
        prefixIcon: Icon(
          icone,
          color: CoresApp.amarelo,
          size: 20,
        ),
        filled: true,
        fillColor: const Color(0xFF050505),
        errorStyle: const TextStyle(
          color: Colors.redAccent,
          fontWeight: FontWeight.w700,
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