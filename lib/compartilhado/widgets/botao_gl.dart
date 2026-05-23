import 'package:flutter/material.dart';

import '../../tema/cores_app.dart';

class BotaoGl extends StatelessWidget {
  const BotaoGl({
    super.key,
    required this.texto,
    required this.aoClicar,
    this.carregando = false,
  });

  final String texto;
  final VoidCallback? aoClicar;
  final bool carregando;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: carregando ? null : aoClicar,
        style: ElevatedButton.styleFrom(
          backgroundColor: CoresApp.amarelo,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: carregando
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.black,
                ),
              )
            : Text(
                texto,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
      ),
    );
  }
}