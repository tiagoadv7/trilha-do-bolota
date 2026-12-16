import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../tema.dart';
import 'animacoes.dart';

/// Seta que vai e volta, mostrando onde tocar para quem ainda não lê.
/// [direcao] é para onde ela aponta: (0, 1) para baixo, (-1, 0) para a esquerda.
class SetaGuia extends StatefulWidget {
  final Offset direcao;
  final double tamanho;
  const SetaGuia({
    super.key,
    this.direcao = const Offset(0, 1),
    this.tamanho = 44,
  });

  @override
  State<SetaGuia> createState() => _SetaGuiaState();
}

class _SetaGuiaState extends State<SetaGuia>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.translate(
          offset: widget.direcao * (8 * Curves.easeInOut.transform(_c.value)),
          child: child,
        ),
        child: Transform.rotate(
          // O desenho original aponta para baixo.
          angle: widget.direcao.direction - pi / 2,
          child: CustomPaint(
            size: Size.square(widget.tamanho),
            painter: const _PintorDaSeta(),
          ),
        ),
      ),
    ),
  );
}

class _PintorDaSeta extends CustomPainter {
  const _PintorDaSeta();

  @override
  void paint(Canvas canvas, Size size) {
    final l = size.width;
    final forma = Path()
      ..moveTo(l * .34, l * .1)
      ..lineTo(l * .66, l * .1)
      ..lineTo(l * .66, l * .46)
      ..lineTo(l * .9, l * .46)
      ..lineTo(l * .5, l * .9)
      ..lineTo(l * .1, l * .46)
      ..lineTo(l * .34, l * .46)
      ..close();
    // Contorno branco e sombra, para aparecer em qualquer fundo.
    Paint traco(Color cor, double largura) => Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = largura;
    canvas
      ..drawPath(forma, traco(tinta, l * .24))
      ..drawPath(forma, traco(Colors.white, l * .17))
      ..drawPath(forma, traco(expenseColor, l * .06))
      ..drawPath(forma, Paint()..color = expenseColor);
  }

  @override
  bool shouldRepaint(_PintorDaSeta antigo) => false;
}

/// Botão de seguir em frente: pulsa, tem um ícone grande e uma seta apontando.
class BotaoGuiado extends StatelessWidget {
  final String texto;
  final IconData icone;
  final VoidCallback aoTocar;
  const BotaoGuiado({
    super.key,
    required this.texto,
    required this.icone,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Center(child: SetaGuia()),
      const SizedBox(height: 14),
      // Folga nos lados para o botão crescer sem encostar na borda.
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Pulsante(
          ativo: true,
          child: ElevatedButton(
            onPressed: aoTocar,
            style: ElevatedButton.styleFrom(minimumSize: const Size(64, 68)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: Text(texto, textAlign: TextAlign.center)),
                const SizedBox(width: 14),
                FaIcon(icone, size: 30),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
