import 'package:flutter/material.dart';

import '../tema.dart';

class ItemDaBarra {
  final IconData icone;
  final String nome;
  const ItemDaBarra(this.icone, this.nome);
}

/// Barra azul-marinho com recorte e ícone flutuante, como no FinançasApp.
/// Aqui o recorte desliza até a aba escolhida e os cantos são arredondados.
class BarraInferior extends StatelessWidget {
  static const double altura = 78;
  static const double _raio = 28;

  final List<ItemDaBarra> itens;
  final int selecionado;
  final ValueChanged<int> aoTocar;

  const BarraInferior({
    super.key,
    required this.itens,
    required this.selecionado,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    final folga = MediaQuery.paddingOf(context).bottom;
    final cor = context.escuro ? barraEscura : barraClara;
    return LayoutBuilder(
      builder: (context, limites) {
        final larguraItem = limites.maxWidth / itens.length;
        return TweenAnimationBuilder<double>(
          tween: Tween(end: larguraItem * (selecionado + 0.5)),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeInOutCubic,
          builder: (context, centro, _) => SizedBox(
            height: altura + folga,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _PintorDaBarra(centro, cor)),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: altura,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Row(
                      children: [
                        for (var i = 0; i < itens.length; i++)
                          Expanded(child: _botao(i)),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: centro - _raio,
                  top: -_raio - 6,
                  child: IgnorePointer(
                    child: Container(
                      width: _raio * 2,
                      height: _raio * 2,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withAlpha(90),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        itens[selecionado].icone,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _botao(int i) {
    final ativo = i == selecionado;
    return Semantics(
      button: true,
      selected: ativo,
      label: itens[i].nome,
      excludeSemantics: true,
      onTap: () => aoTocar(i),
      child: InkResponse(
        onTap: () => aoTocar(i),
        radius: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: ativo ? 0 : 1,
              child: Icon(
                itens[i].icone,
                color: Colors.white.withAlpha(200),
                size: 22,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              itens[i].nome,
              style: TextStyle(
                fontSize: 13,
                fontWeight: ativo ? FontWeight.bold : FontWeight.w500,
                color: Colors.white.withAlpha(ativo ? 255 : 200),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _PintorDaBarra extends CustomPainter {
  final double centro;
  final Color cor;
  const _PintorDaBarra(this.centro, this.cor);

  @override
  void paint(Canvas canvas, Size size) {
    final corpo = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: const Radius.circular(24),
          topRight: const Radius.circular(24),
        ),
      );
    final recorte = Path()
      ..addOval(Rect.fromCircle(center: Offset(centro, -6), radius: 34));
    final forma = Path.combine(PathOperation.difference, corpo, recorte);
    canvas.drawShadow(forma, Colors.black54, 8, false);
    canvas.drawPath(forma, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(_PintorDaBarra antigo) =>
      antigo.centro != centro || antigo.cor != cor;
}
