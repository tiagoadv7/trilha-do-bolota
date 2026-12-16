import 'dart:math';

import '../dados/conteudo.dart';

enum TipoExercicio { ouvir, balao, inicial, palavra, montar }

enum Resultado { acertou, errou, continua, ignorado }

class Exercicio {
  final TipoExercicio tipo;

  /// Resposta certa (letra, sílaba ou palavra inteira).
  final String certo;

  /// Palavra desenhada, quando há figura.
  final String? figura;

  /// Alternativas, balões ou peças, conforme o tipo.
  final List<String> opcoes;

  /// Sílabas na ordem certa (só no jogo de montar).
  final List<String> silabas;
  final String pergunta;
  final String fala;

  const Exercicio({
    required this.tipo,
    required this.certo,
    required this.opcoes,
    required this.pergunta,
    required this.fala,
    this.figura,
    this.silabas = const [],
  });
}

/// Monta os seis exercícios de uma lição.
/// [nivel]: 0 = não conhece letras, 1 = conhece algumas, 2 = junta sílabas.
class GeradorDeLicao {
  final Random _sorte;
  final int nivel;

  GeradorDeLicao({required this.nivel, Random? sorte})
    : _sorte = sorte ?? Random();

  List<T> _misturar<T>(Iterable<T> itens) => itens.toList()..shuffle(_sorte);

  List<String> _opcoes(String certo, List<String> banco) => _misturar([
    certo,
    ..._misturar(banco.where((x) => x != certo)).take(nivel + 1),
  ]);

  Exercicio _ouvir(String alvo, List<String> banco) {
    final tipo = alvo.length == 1 ? 'letra' : 'sílaba';
    return Exercicio(
      tipo: TipoExercicio.ouvir,
      certo: alvo,
      opcoes: _opcoes(alvo, banco),
      pergunta: 'Escute e toque na $tipo',
      fala: 'Toque na $tipo: ${alvo.toLowerCase()}',
    );
  }

  Exercicio _balao(String alvo, List<String> banco) {
    final outros = _misturar(banco.where((x) => x != alvo));
    return Exercicio(
      tipo: TipoExercicio.balao,
      certo: alvo,
      opcoes: _misturar([
        for (var i = 0; i < 3; i++) alvo,
        for (var i = 0; i < 3; i++) outros[i % outros.length],
      ]),
      pergunta: 'Estoure os 3 balões com $alvo',
      fala: 'Estoure os balões com ${alvo.toLowerCase()}',
    );
  }

  Exercicio _inicial(String palavra, List<String> banco) {
    final certo = banco.first.length == 1
        ? palavra[0]
        : silabasPorPalavra[palavra]!.first;
    final p = palavra.toLowerCase();
    return Exercicio(
      tipo: TipoExercicio.inicial,
      certo: certo,
      figura: palavra,
      opcoes: _opcoes(certo, banco),
      pergunta: 'Como começa esta palavra?',
      fala: '$p. Como começa $p?',
    );
  }

  Exercicio _palavra(String palavra) => Exercicio(
    tipo: TipoExercicio.palavra,
    certo: palavra,
    figura: palavra,
    opcoes: _opcoes(palavra, palavras),
    pergunta: 'Onde está escrito o nome?',
    fala: 'Onde está escrito ${palavra.toLowerCase()}?',
  );

  Exercicio _montar(String palavra) {
    final silabas = silabasPorPalavra[palavra]!;
    final extras = _misturar(
      const [
        'BE',
        'MO',
        'LI',
        'SU',
        'DE',
        'PE',
      ].where((x) => !silabas.contains(x)),
    ).take(nivel);
    return Exercicio(
      tipo: TipoExercicio.montar,
      certo: palavra,
      figura: palavra,
      silabas: silabas,
      opcoes: _misturar([...silabas, ...extras]),
      pergunta: 'Monte a palavra',
      fala: 'Monte a palavra: ${palavra.toLowerCase()}',
    );
  }

  List<Exercicio> gerar(Licao licao) {
    final a = _misturar(licao.alvos);
    switch (licao.tipo) {
      case TipoLicao.vogais:
        final p = _misturar(licao.palavras);
        return [
          _ouvir(a[0], vogais),
          _balao(a[1], vogais),
          _inicial(p[0], vogais),
          _ouvir(a.last, vogais),
          _balao(a[0], vogais),
          _inicial(p[1], vogais),
        ];
      case TipoLicao.familia:
        final p = _misturar(licao.palavras);
        return [
          _balao(a[0], licao.alvos),
          _ouvir(a[1], licao.alvos),
          _inicial(p[0], licao.alvos),
          _montar(p[0]),
          _montar(p[1]),
          _palavra(p[_sorte.nextInt(p.length)]),
        ];
      case TipoLicao.festa:
        final p = _misturar(palavrasDeMontar);
        return [
          _palavra(p[0]),
          _montar(p[1]),
          _palavra(p[2]),
          _montar(p[3]),
          _balao(a[0], licao.alvos),
          _montar(p[4]),
        ];
    }
  }
}

/// Estado de uma lição em andamento. Sem nada de tela, para ser testável.
class Partida {
  final List<Exercicio> exercicios;
  int indice = 0;
  int moedas = 0;
  int erros = 0;
  int errosNoExercicio = 0;
  bool resolvido = false;

  /// Alternativas já usadas: erradas, balões estourados ou peças encaixadas.
  final Set<int> usadas = {};

  /// Quantas sílabas já estão no lugar.
  int postas = 0;

  /// O que a criança mais errou, por letra, sílaba ou palavra.
  final Map<String, int> dificuldades = {};

  Partida(this.exercicios);

  Exercicio get atual => exercicios[indice];
  bool get ultimo => indice == exercicios.length - 1;

  /// Depois de dois erros a resposta certa passa a piscar.
  bool get darAjuda => errosNoExercicio >= 2 && !resolvido;
  int get moedasDoExercicio => errosNoExercicio == 0 ? 2 : 1;
  double get progresso => (indice + (resolvido ? 1 : 0)) / exercicios.length;
  int get estrelas => erros <= 1 ? 3 : (erros <= 4 ? 2 : 1);

  bool ehResposta(int i) {
    final ex = atual;
    if (usadas.contains(i)) return false;
    if (ex.tipo == TipoExercicio.montar) {
      return postas < ex.silabas.length && ex.opcoes[i] == ex.silabas[postas];
    }
    return ex.opcoes[i] == ex.certo;
  }

  Resultado tocar(int i) {
    if (resolvido || usadas.contains(i)) return Resultado.ignorado;
    final ex = atual;
    if (!ehResposta(i)) {
      erros++;
      errosNoExercicio++;
      dificuldades.update(ex.certo, (n) => n + 1, ifAbsent: () => 1);
      final apagaErrada =
          ex.tipo != TipoExercicio.balao && ex.tipo != TipoExercicio.montar;
      if (apagaErrada) usadas.add(i);
      return Resultado.errou;
    }
    switch (ex.tipo) {
      case TipoExercicio.balao:
        usadas.add(i);
        if (usadas.length < 3) return Resultado.continua;
      case TipoExercicio.montar:
        usadas.add(i);
        postas++;
        if (postas < ex.silabas.length) return Resultado.continua;
      default:
        break;
    }
    resolvido = true;
    moedas += moedasDoExercicio;
    return Resultado.acertou;
  }

  void avancar() {
    if (ultimo) return;
    indice++;
    errosNoExercicio = 0;
    resolvido = false;
    postas = 0;
    usadas.clear();
  }
}
