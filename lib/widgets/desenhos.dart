import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../dados/conteudo.dart';
import '../dados/figuras.dart';

/// Desenho de uma palavra do jogo.
class Figura extends StatelessWidget {
  final String palavra;
  final double tamanho;
  const Figura(this.palavra, {super.key, required this.tamanho});

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">${figuras[palavra]}</svg>',
    width: tamanho,
    height: tamanho,
    semanticsLabel: palavra.toLowerCase(),
  );
}

/// O mascote, com as roupas que estiver usando.
class Bolota extends StatelessWidget {
  final double tamanho;
  final Map<Lugar, String> veste;
  final bool feliz;
  const Bolota({
    super.key,
    required this.tamanho,
    this.veste = const {},
    this.feliz = false,
  });

  static String svg({Map<Lugar, String> veste = const {}, bool feliz = false}) {
    final visiveis = {...veste.values, feliz ? 'feliz' : 'normal'};
    final corpo = partesDoBolota
        .where((p) => p.$1 == null || visiveis.contains(p.$1))
        .map((p) => p.$2)
        .join();
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-6 0 212 210">$corpo</svg>';
  }

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    svg(veste: veste, feliz: feliz),
    width: tamanho,
    height: tamanho,
    semanticsLabel: 'Bolota, o tatu-bola',
  );
}
