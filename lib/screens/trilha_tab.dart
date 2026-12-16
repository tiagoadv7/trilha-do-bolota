import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../dados/conteudo.dart';
import '../models/progresso.dart';
import '../tema.dart';
import '../widgets/animacoes.dart';
import '../widgets/cartoes.dart';
import '../widgets/desenhos.dart';
import '../widgets/seta.dart';
import 'inicio_screen.dart';
import 'licao_screen.dart';

class TrilhaTab extends StatefulWidget {
  const TrilhaTab({super.key});

  @override
  State<TrilhaTab> createState() => _TrilhaTabState();
}

class _TrilhaTabState extends State<TrilhaTab> {
  static const double _passo = 156;
  static const double _topo = 76;
  final _rolagem = ScrollController();
  int? _ultimaParada;

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  double _y(int i) => _topo + i * _passo;
  double _x(int i, double largura) =>
      largura * (0.5 + 0.22 * sin(i * 1.25 + 0.4));

  /// Desliza com suavidade até a parada da vez.
  void _irAte(int parada) {
    if (_ultimaParada == parada) return;
    _ultimaParada = parada;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_rolagem.hasClients) return;
      final alvo = (_y(parada) - 180).clamp(
        0.0,
        _rolagem.position.maxScrollExtent,
      );
      final distancia = (alvo - _rolagem.offset).abs();
      if (distancia < 1) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _rolagem.jumpTo(alvo);
        return;
      }
      _rolagem.animateTo(
        alvo,
        duration: Duration(milliseconds: min(1600, 500 + distancia.round())),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Progresso>();
    final atual = p.paradaAtual;
    final escuro = context.escuro;
    _irAte(atual);
    return ColoredBox(
      color: escuro ? const Color(0xFF1F4D3A) : const Color(0xFFBFE8C5),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          controller: _rolagem,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox(
                height: _y(licoes.length - 1) + 100 + folgaDaBarra(context),
                child: LayoutBuilder(
                  builder: (context, limites) {
                    final w = limites.maxWidth;
                    final lado = _x(atual, w) > w / 2 ? -1 : 1;
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _PintorDaTrilha(
                              [
                                for (var i = 0; i < licoes.length; i++)
                                  Offset(_x(i, w), _y(i)),
                              ],
                              borda: escuro
                                  ? const Color(0xFF2F6B51)
                                  : const Color(0xFF93D09D),
                              miolo: escuro
                                  ? const Color(0xFF8A7F5C)
                                  : const Color(0xFFFFF4D1),
                            ),
                          ),
                        ),
                        for (var i = 1; i < licoes.length; i += 2)
                          if (i != atual)
                            Positioned(
                              left: _x(i, w) > w / 2 ? w * 0.06 : w * 0.82,
                              top: _y(i) - 24,
                              child: const FaIcon(
                                FontAwesomeIcons.tree,
                                size: 46,
                                color: Color(0xFF2E8B57),
                              ),
                            ),
                        for (var i = 0; i < licoes.length; i++)
                          Positioned(
                            left: _x(i, w) - 80,
                            top: _y(i) - 42,
                            width: 160,
                            child: _Parada(indice: i, atual: i == atual),
                          ),
                        // Do lado livre, apontando para a parada da vez.
                        Positioned(
                          left: _x(atual, w) - lado * 76 - 20,
                          top: _y(atual) - 20,
                          child: SetaGuia(
                            tamanho: 40,
                            direcao: Offset(lado.toDouble(), 0),
                          ),
                        ),
                        Positioned(
                          left: _x(atual, w) + lado * w * 0.34 - 46,
                          top: _y(atual) - 46,
                          child: IgnorePointer(
                            child: Flutuante(
                              child: Bolota(tamanho: 92, veste: p.veste),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Parada extends StatelessWidget {
  final int indice;
  final bool atual;
  const _Parada({required this.indice, required this.atual});

  void _abrir(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => LicaoScreen(indice: indice)));

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Progresso>();
    final licao = licoes[indice];
    final aberta = p.liberada(indice);
    final feitas = p.estrelas[indice];
    final Color fundo;
    if (!aberta) {
      fundo = context.escuro
          ? const Color(0xFF4B5563)
          : const Color(0xFFD5DEE6);
    } else if (atual) {
      fundo = moedaColor;
    } else {
      fundo = feitas != null ? const Color(0xFF047857) : primaryColor;
    }
    final aoTocar = aberta ? () => _abrir(context) : null;

    return Column(
      children: [
        Pulsante(
          ativo: atual,
          child: Semantics(
            button: true,
            enabled: aberta,
            label: aberta ? licao.nome : '${licao.nome}, fechada',
            excludeSemantics: true,
            onTap: aoTocar,
            child: Material(
              key: ValueKey('parada-$indice'),
              color: fundo,
              elevation: 3,
              shape: const CircleBorder(
                side: BorderSide(color: Colors.white, width: 5),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: aoTocar,
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: Center(
                    child: aberta
                        ? Text(
                            licao.letra,
                            style: TextStyle(
                              fontSize: licao.letra.length > 2 ? 24 : 32,
                              fontWeight: FontWeight.w900,
                              color: feitas != null && !atual
                                  ? Colors.white
                                  : tinta,
                            ),
                          )
                        : FaIcon(
                            FontAwesomeIcons.lock,
                            size: 26,
                            color: context.escuro
                                ? Colors.white70
                                : const Color(0xFF4B6172),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: context.cartao,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                licao.nome,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: context.texto,
                ),
              ),
              if (feitas != null)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Estrelas(feitas, tamanho: 15),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PintorDaTrilha extends CustomPainter {
  final List<Offset> pontos;
  final Color borda;
  final Color miolo;
  const _PintorDaTrilha(
    this.pontos, {
    required this.borda,
    required this.miolo,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()..moveTo(pontos.first.dx, pontos.first.dy);
    for (var i = 1; i < pontos.length; i++) {
      final a = pontos[i - 1], b = pontos[i];
      final meio = (a.dy + b.dy) / 2;
      caminho.cubicTo(a.dx, meio, b.dx, meio, b.dx, b.dy);
    }
    for (final (cor, largura) in [(borda, 54.0), (miolo, 38.0)]) {
      canvas.drawPath(
        caminho,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = largura
          ..color = cor,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDaTrilha antigo) =>
      antigo.borda != borda || antigo.pontos.first != pontos.first;
}
