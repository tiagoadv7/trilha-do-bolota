import 'package:flutter/material.dart';

import '../tema.dart';

/// Botão grande com letra, sílaba ou palavra.
class Peca extends StatelessWidget {
  final String texto;
  final Size tamanho;
  final double fonte;
  final Color fundo;
  final Color borda;
  final Color? corDoTexto;
  final bool apagada;
  final VoidCallback aoTocar;

  const Peca({
    super.key,
    required this.texto,
    required this.tamanho,
    required this.fonte,
    required this.fundo,
    required this.borda,
    required this.apagada,
    required this.aoTocar,
    this.corDoTexto,
  });

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    duration: const Duration(milliseconds: 200),
    opacity: apagada ? 0.3 : 1,
    child: Material(
      color: fundo,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borda, width: 3),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: apagada ? null : aoTocar,
        child: SizedBox.fromSize(
          size: tamanho,
          child: Center(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: fonte,
                fontWeight: FontWeight.w900,
                color: corDoTexto ?? context.texto,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Lugar onde a sílaba encaixa no jogo de montar.
class EspacoDeSilaba extends StatelessWidget {
  final String? silaba;
  const EspacoDeSilaba(this.silaba, {super.key});

  @override
  Widget build(BuildContext context) {
    final cheio = silaba != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 104,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cheio ? context.fundoCerto : primaryColor.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cheio ? successColor : context.textoSuave.withAlpha(120),
          width: 2,
        ),
      ),
      child: Text(
        silaba ?? '',
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w900,
          color: context.texto,
        ),
      ),
    );
  }
}

class Balao extends StatelessWidget {
  static const _cores = [
    (Color(0xFF0369A1), Colors.white),
    (moedaColor, tinta),
    (Color(0xFFBE123C), Colors.white),
    (Color(0xFF047857), Colors.white),
    (Color(0xFFFB923C), tinta),
    (Color(0xFF6D28D9), Colors.white),
  ];

  final String texto;
  final int indice;
  final VoidCallback aoTocar;
  const Balao({
    super.key,
    required this.texto,
    required this.indice,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    final (cor, letra) = _cores[indice % _cores.length];
    return Semantics(
      button: true,
      label: 'Balão $texto',
      excludeSemantics: true,
      onTap: aoTocar,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: CustomPaint(
          painter: _PintorDeBalao(cor, context.textoSuave),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Center(
              child: Text(
                texto,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: letra,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorDeBalao extends CustomPainter {
  final Color cor;
  final Color fio;
  const _PintorDeBalao(this.cor, this.fio);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    Paint traco(Color cor, double largura) => Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = largura;
    final cheio = Paint()..color = cor;

    canvas.drawPath(
      Path()
        ..moveTo(cx, 108)
        ..cubicTo(cx - 10, 118, cx + 10, 124, cx, size.height),
      traco(fio, 2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx, 98)
        ..lineTo(cx - 8, 112)
        ..lineTo(cx + 8, 112)
        ..close(),
      cheio,
    );
    canvas.drawOval(Rect.fromLTWH(3, 0, size.width - 6, 104), cheio);
    canvas.drawPath(
      Path()
        ..moveTo(20, 40)
        ..quadraticBezierTo(22, 22, 36, 15),
      traco(Colors.white.withAlpha(150), 6),
    );
  }

  @override
  bool shouldRepaint(_PintorDeBalao antigo) =>
      antigo.cor != cor || antigo.fio != fio;
}
