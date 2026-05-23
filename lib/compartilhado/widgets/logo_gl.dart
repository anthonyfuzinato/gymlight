import 'package:flutter/material.dart';

import '../../tema/cores_app.dart';

class LogoGl extends StatelessWidget {
  const LogoGl({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            color: CoresApp.amarelo,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.fitness_center,
            color: Colors.black,
            size: 42,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'GymLight',
          style: TextStyle(
            color: CoresApp.amarelo,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}