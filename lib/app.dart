import 'package:flutter/material.dart';

import 'rotas.dart';
import 'tema/cores_app.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GymLight',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: CoresApp.fundo,
        primaryColor: CoresApp.amarelo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: CoresApp.amarelo,
          brightness: Brightness.dark,
        ),
      ),
      initialRoute: RotasApp.login,
      routes: RotasApp.rotas,
    );
  }
}