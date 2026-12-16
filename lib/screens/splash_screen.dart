import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/progresso.dart';
import '../tema.dart';
import '../widgets/desenhos.dart';
import 'boas_vindas_screen.dart';
import 'inicio_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrada;
  late final Timer _relogio;

  @override
  void initState() {
    super.initState();
    _entrada = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _relogio = Timer(const Duration(milliseconds: 1300), _abrir);
  }

  void _abrir() {
    final iniciado = context.read<Progresso>().iniciado;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) =>
            iniciado ? const InicioScreen() : const BoasVindasScreen(),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _relogio.cancel();
    _entrada.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 170,
            height: 170,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(
                  width: 170,
                  height: 170,
                  child: CircularProgressIndicator(
                    color: primaryColor,
                    strokeWidth: 5,
                  ),
                ),
                ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _entrada,
                    curve: Curves.easeOutBack,
                  ),
                  child: const Bolota(tamanho: 112, feliz: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Trilha do Bolota',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: context.texto,
            ),
          ),
        ],
      ),
    ),
  );
}
