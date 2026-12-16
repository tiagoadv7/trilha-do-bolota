import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../dados/conteudo.dart';
import '../models/partida.dart';
import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../tema.dart';
import '../widgets/animacoes.dart';
import '../widgets/desenhos.dart';
import '../widgets/pecas.dart';
import '../widgets/seta.dart';
import 'resultado_screen.dart';

class LicaoScreen extends StatefulWidget {
  final int indice;

  /// Fixa o sorteio dos exercícios nos testes.
  final Random? sorte;
  const LicaoScreen({super.key, required this.indice, this.sorte});

  @override
  State<LicaoScreen> createState() => _LicaoScreenState();
}

class _LicaoScreenState extends State<LicaoScreen> {
  static const _elogios = [
    'Muito bem!',
    'Isso aí!',
    'Você conseguiu!',
    'Que legal!',
    'Acertou!',
  ];

  static const _convite = 'Clique em continuar!';

  late final Partida _partida;
  late final AudioService _audio;
  Timer? _relogio;
  int _tremido = -1;
  int _vezes = 0;
  bool _quase = false;
  String _elogio = '';

  @override
  void initState() {
    super.initState();
    _audio = context.read<AudioService>();
    final gerador = GeradorDeLicao(
      nivel: context.read<Progresso>().nivel,
      sorte: widget.sorte,
    );
    _partida = Partida(gerador.gerar(licoes[widget.indice]));
    _audio.falar(_partida.atual.fala);
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  void _tocar(int i) {
    final ex = _partida.atual;
    final resultado = _partida.tocar(i);
    if (resultado == Resultado.ignorado) return;
    _relogio?.cancel();
    setState(() => _quase = resultado == Resultado.errou);
    switch (resultado) {
      case Resultado.errou:
        _tremido = i;
        _vezes++;
        _audio.tocar(Efeito.erro);
        _audio.falar('Quase! ${ex.fala}');
        _relogio = Timer(
          const Duration(milliseconds: 2200),
          () => setState(() => _quase = false),
        );
      case Resultado.continua:
        final balao = ex.tipo == TipoExercicio.balao;
        _audio.tocar(balao ? Efeito.estouro : Efeito.encaixe);
        if (!balao) _audio.falar(ex.opcoes[i].toLowerCase());
      case Resultado.acertou:
        _elogio = _elogios[Random().nextInt(_elogios.length)];
        _audio.tocar(Efeito.acerto);
        _audio.falar('$_elogio ${ex.certo.toLowerCase()}. $_convite');
        // Lembra de novo se a criança ficar parada.
        _relogio = Timer(
          const Duration(seconds: 9),
          () => _audio.falar(_convite),
        );
      case Resultado.ignorado:
        break;
    }
  }

  void _continuar() {
    _relogio?.cancel();
    if (_partida.ultimo) {
      final resumo = context.read<Progresso>().concluir(
        widget.indice,
        _partida,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultadoScreen(resumo: resumo),
        ),
      );
      return;
    }
    setState(() {
      _partida.avancar();
      _quase = false;
      _tremido = -1;
    });
    _audio.falar(_partida.atual.fala);
  }

  void _sair() {
    _audio.calar();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close, size: 28),
        tooltip: 'Sair da lição',
        onPressed: _sair,
      ),
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(right: 24),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _partida.progresso),
          duration: const Duration(milliseconds: 400),
          builder: (_, valor, _) => LinearProgressIndicator(
            value: valor,
            minHeight: 16,
            borderRadius: BorderRadius.circular(8),
            color: successColor,
            backgroundColor: context.escuro
                ? const Color(0xFF374151)
                : const Color(0xFFE5E7EB),
            semanticsLabel: 'Progresso da lição',
          ),
        ),
      ),
    ),
    body: Column(
      children: [
        Expanded(child: _jogo()),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: _partida.resolvido
              ? _painelCerto()
              : _quase
              ? _painelQuase()
              : const SizedBox(width: double.infinity),
        ),
      ],
    ),
  );

  Widget _jogo() {
    final ex = _partida.atual;
    final semVoz = !context.watch<AudioService>().podeOuvir;
    final ouvir = ex.tipo == TipoExercicio.ouvir;
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 520,
              minHeight: max(0, limites.maxHeight - 40),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  children: [
                    IconButton.filled(
                      onPressed: () =>
                          _audio.falar(_partida.resolvido ? _convite : ex.fala),
                      tooltip: 'Ouvir de novo',
                      style: IconButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: tinta,
                        fixedSize: const Size(60, 60),
                      ),
                      icon: const FaIcon(FontAwesomeIcons.volumeHigh, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        // Sem voz, a criança precisa ver o que procurar.
                        ouvir && semVoz
                            ? '${ex.pergunta} ${ex.certo}'
                            : ex.pergunta,
                        style: TextStyle(
                          fontSize: 22,
                          height: 1.2,
                          fontWeight: FontWeight.bold,
                          color: context.texto,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (ex.figura != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Figura(
                        ex.figura!,
                        tamanho: (limites.maxHeight * 0.26).clamp(90.0, 160.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (ouvir) ...[
                  Bolota(
                    tamanho: 150,
                    veste: context.watch<Progresso>().veste,
                    feliz: _partida.resolvido,
                  ),
                  const SizedBox(height: 20),
                ],
                switch (ex.tipo) {
                  TipoExercicio.balao => _baloes(ex),
                  TipoExercicio.montar => _montagem(ex),
                  _ => _alternativas(ex),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Treme quando a criança erra e pulsa quando precisa de ajuda.
  Widget _reagir(int i, Widget child) => Tremor(
    vez: i == _tremido ? _vezes : 0,
    child: Pulsante(
      ativo: _partida.darAjuda && _partida.ehResposta(i),
      child: child,
    ),
  );

  Widget _alternativas(Exercicio ex) {
    final longa = ex.tipo == TipoExercicio.palavra;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 14,
      children: [
        for (final (i, texto) in ex.opcoes.indexed)
          _reagir(
            i,
            Peca(
              texto: texto,
              tamanho: longa ? const Size(148, 92) : const Size(116, 104),
              fonte: longa ? 26 : 46,
              fundo: _partida.resolvido && texto == ex.certo
                  ? context.fundoCerto
                  : context.cartao,
              borda: _partida.resolvido && texto == ex.certo
                  ? successColor
                  : primaryColor,
              apagada: _partida.usadas.contains(i),
              aoTocar: () => _tocar(i),
            ),
          ),
      ],
    );
  }

  Widget _montagem(Exercicio ex) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (i, silaba) in ex.silabas.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: EspacoDeSilaba(i < _partida.postas ? silaba : null),
            ),
        ],
      ),
      const SizedBox(height: 22),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (i, texto) in ex.opcoes.indexed)
            _reagir(
              i,
              Peca(
                texto: texto,
                tamanho: const Size(100, 80),
                fonte: 34,
                fundo: moedaColor,
                borda: moedaColor,
                corDoTexto: tinta,
                apagada: _partida.usadas.contains(i),
                aoTocar: () => _tocar(i),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _baloes(Exercicio ex) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 18,
    children: [
      for (final (i, texto) in ex.opcoes.indexed)
        SizedBox(
          key: ValueKey('${_partida.indice}-$i'),
          width: 98,
          height: 136,
          child: _partida.usadas.contains(i)
              ? const Center(
                  child: FaIcon(
                    FontAwesomeIcons.burst,
                    size: 58,
                    color: moedaColor,
                  ),
                )
              : Flutuante(
                  fase: i * 0.17,
                  child: _reagir(
                    i,
                    Balao(texto: texto, indice: i, aoTocar: () => _tocar(i)),
                  ),
                ),
        ),
    ],
  );

  Widget _painel({required Color cor, required Widget child}) => Container(
    width: double.infinity,
    padding: EdgeInsets.fromLTRB(
      20,
      16,
      20,
      20 + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: BoxDecoration(
      color: cor,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    ),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: child,
      ),
    ),
  );

  Widget _painelCerto() {
    final ganho = _partida.moedasDoExercicio;
    final estilo = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: context.texto,
    );
    return _painel(
      cor: context.fundoCerto,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const FaIcon(
                FontAwesomeIcons.solidCircleCheck,
                color: successColor,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(_elogio, style: estilo)),
              Text(ganho == 1 ? '+1 moeda' : '+$ganho moedas', style: estilo),
            ],
          ),
          const SizedBox(height: 12),
          BotaoGuiado(
            texto: 'Continuar',
            icone: FontAwesomeIcons.circleArrowRight,
            aoTocar: _continuar,
          ),
        ],
      ),
    );
  }

  Widget _painelQuase() => _painel(
    cor: context.fundoQuase,
    child: Text(
      'Quase! Tente mais uma vez.',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: context.texto,
      ),
    ),
  );
}
