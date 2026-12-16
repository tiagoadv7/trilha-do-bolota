import 'dart:math';

import 'package:flutter/material.dart';

/// Sobe e desce devagar. Fica parado se o aparelho pedir menos movimento.
class Flutuante extends StatefulWidget {
  final Widget child;
  final double fase;
  const Flutuante({super.key, required this.child, this.fase = 0});

  @override
  State<Flutuante> createState() => _FlutuanteState();
}

class _FlutuanteState extends State<Flutuante>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, 5 * sin(2 * pi * (_c.value + widget.fase))),
      child: child,
    ),
  );
}

/// Cresce e diminui para chamar atenção quando [ativo].
class Pulsante extends StatefulWidget {
  final Widget child;
  final bool ativo;
  const Pulsante({super.key, required this.child, required this.ativo});

  @override
  State<Pulsante> createState() => _PulsanteState();
}

class _PulsanteState extends State<Pulsante>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  void _atualizar() {
    if (widget.ativo && !MediaQuery.disableAnimationsOf(context)) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _atualizar();
  }

  @override
  void didUpdateWidget(Pulsante antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.ativo != widget.ativo) _atualizar();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

/// Balança para os lados sempre que [vez] muda.
class Tremor extends StatelessWidget {
  final Widget child;
  final int vez;
  const Tremor({super.key, required this.child, required this.vez});

  @override
  Widget build(BuildContext context) {
    if (vez == 0 || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(vez),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      child: child,
      builder: (_, t, child) => Transform.translate(
        offset: Offset(8 * (1 - t) * sin(t * pi * 5), 0),
        child: child,
      ),
    );
  }
}
