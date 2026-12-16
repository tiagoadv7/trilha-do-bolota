import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../tema.dart';

const List<String> nomesDosNiveis = [
  'Ainda não conhece',
  'Conhece algumas',
  'Já junta sílabas',
];

/// Cartão com contorno e faixa colorida no topo, como os do FinançasApp.
class CartaoColorido extends StatelessWidget {
  final Color cor;
  final Widget child;
  final EdgeInsets padding;
  const CartaoColorido({
    super.key,
    required this.cor,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: cor),
    ),
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cor, width: 4)),
      ),
      padding: padding,
      child: child,
    ),
  );
}

/// Pílula com o total de moedas.
class Moedas extends StatelessWidget {
  final int total;
  const Moedas(this.total, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$total moedas',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: moedaColor.withAlpha(60),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FaIcon(
            FontAwesomeIcons.coins,
            size: 16,
            color: Color(0xFFD9A400),
          ),
          const SizedBox(width: 8),
          Text(
            '$total',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: context.texto,
            ),
          ),
        ],
      ),
    ),
  );
}

class Estrelas extends StatelessWidget {
  final int total;
  final double tamanho;
  const Estrelas(this.total, {super.key, required this.tamanho});

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$total de 3 estrelas',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tamanho * 0.06),
            child: FaIcon(
              i < total ? FontAwesomeIcons.solidStar : FontAwesomeIcons.star,
              size: tamanho,
              color: i < total ? moedaColor : context.textoSuave.withAlpha(140),
            ),
          ),
      ],
    ),
  );
}

/// Botão de escolha usado no começo e na área dos adultos.
class Escolha extends StatelessWidget {
  final String texto;
  final bool ativo;
  final bool centralizado;
  final VoidCallback aoTocar;
  const Escolha({
    super.key,
    required this.texto,
    required this.ativo,
    required this.aoTocar,
    this.centralizado = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    selected: ativo,
    button: true,
    child: Material(
      color: ativo ? primaryColor.withAlpha(40) : context.cartao,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: ativo ? primaryColor : context.textoSuave.withAlpha(90),
          width: ativo ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            texto,
            textAlign: centralizado ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: context.texto,
            ),
          ),
        ),
      ),
    ),
  );
}
