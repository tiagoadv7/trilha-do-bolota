import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dados/conteudo.dart';
import 'partida.dart';

class ResumoLicao {
  final int estrelas;
  final int moedas;
  final int bonusDoDia;
  final List<String> figurinhasNovas;
  final int carimbos;
  final int meta;

  const ResumoLicao({
    required this.estrelas,
    required this.moedas,
    required this.bonusDoDia,
    required this.figurinhasNovas,
    required this.carimbos,
    required this.meta,
  });

  bool get cartaoCompleto => carimbos >= meta;
}

/// Tudo o que fica guardado no aparelho: nome, recompensas e ajustes.
class Progresso extends ChangeNotifier {
  static const String _chave = 'trilha-do-bolota-v1';
  static const int bonusDiario = 10;
  static const int carimbosPorDia = 3;
  static const String premioInicial = 'Um passeio no parque';

  final SharedPreferences _prefs;
  final DateTime Function() _agora;

  bool iniciado = false;
  bool temaEscuro = false;
  bool som = true;
  String nome = '';
  int nivel = 0;
  int moedas = 0;
  Map<int, int> estrelas = {};
  Set<String> figurinhas = {};
  Set<String> roupasCompradas = {};
  Map<Lugar, String> veste = {};
  String premio = premioInicial;
  int meta = 10;
  int carimbos = 0;
  int carimbosHoje = 0;
  String ultimoDia = '';
  int premiosEntregues = 0;
  int licoesJogadas = 0;
  Map<String, int> dificuldades = {};

  Progresso(this._prefs, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now {
    final salvo = _prefs.getString(_chave);
    if (salvo == null) return;
    try {
      _ler(jsonDecode(salvo) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Progresso salvo ilegível, começando do zero: $e');
    }
  }

  static Future<Progresso> carregar() async =>
      Progresso(await SharedPreferences.getInstance());

  void _ler(Map<String, dynamic> j) {
    iniciado = j['iniciado'] as bool? ?? false;
    temaEscuro = j['temaEscuro'] as bool? ?? false;
    som = j['som'] as bool? ?? true;
    nome = j['nome'] as String? ?? '';
    nivel = j['nivel'] as int? ?? 0;
    moedas = j['moedas'] as int? ?? 0;
    estrelas = (j['estrelas'] as Map<String, dynamic>? ?? {}).map(
      (k, v) => MapEntry(int.parse(k), v as int),
    );
    figurinhas = (j['figurinhas'] as List<dynamic>? ?? [])
        .cast<String>()
        .toSet();
    roupasCompradas = (j['roupas'] as List<dynamic>? ?? [])
        .cast<String>()
        .toSet();
    veste = (j['veste'] as Map<String, dynamic>? ?? {}).map(
      (k, v) => MapEntry(Lugar.values.byName(k), v as String),
    );
    premio = j['premio'] as String? ?? premioInicial;
    meta = j['meta'] as int? ?? 10;
    carimbos = j['carimbos'] as int? ?? 0;
    carimbosHoje = j['carimbosHoje'] as int? ?? 0;
    ultimoDia = j['ultimoDia'] as String? ?? '';
    premiosEntregues = j['premiosEntregues'] as int? ?? 0;
    licoesJogadas = j['licoesJogadas'] as int? ?? 0;
    dificuldades = (j['dificuldades'] as Map<String, dynamic>? ?? {})
        .cast<String, int>();
  }

  Map<String, dynamic> _paraJson() => {
    'iniciado': iniciado,
    'temaEscuro': temaEscuro,
    'som': som,
    'nome': nome,
    'nivel': nivel,
    'moedas': moedas,
    'estrelas': estrelas.map((k, v) => MapEntry('$k', v)),
    'figurinhas': figurinhas.toList(),
    'roupas': roupasCompradas.toList(),
    'veste': veste.map((k, v) => MapEntry(k.name, v)),
    'premio': premio,
    'meta': meta,
    'carimbos': carimbos,
    'carimbosHoje': carimbosHoje,
    'ultimoDia': ultimoDia,
    'premiosEntregues': premiosEntregues,
    'licoesJogadas': licoesJogadas,
    'dificuldades': dificuldades,
  };

  void _salvar() {
    _prefs.setString(_chave, jsonEncode(_paraJson()));
    notifyListeners();
  }

  /// Altera ajustes simples (nome, nível, prêmio, som, tema) e guarda.
  void ajustar(void Function(Progresso p) mudanca) {
    mudanca(this);
    carimbos = min(carimbos, meta);
    _salvar();
  }

  String get _hoje => _agora().toIso8601String().substring(0, 10);
  String get premioTexto =>
      premio.trim().isEmpty ? 'Prêmio surpresa' : premio.trim();
  int get faltamCarimbos => max(0, meta - carimbos);
  bool get limiteDeHoje => ultimoDia == _hoje && carimbosHoje >= carimbosPorDia;

  bool liberada(int i) =>
      i == 0 ||
      (nivel == 2 && i <= 2) ||
      estrelas.containsKey(i - 1) ||
      estrelas.containsKey(i);

  /// Primeira parada aberta e ainda não concluída.
  int get paradaAtual {
    for (var i = 0; i < licoes.length; i++) {
      if (liberada(i) && !estrelas.containsKey(i)) return i;
    }
    return licoes.length - 1;
  }

  List<String> get paraTreinar {
    final itens = dificuldades.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return itens.take(4).map((e) => e.key).toList();
  }

  ResumoLicao concluir(int licao, Partida partida) {
    final primeiraDoDia = ultimoDia != _hoje;
    if (primeiraDoDia) carimbosHoje = 0;
    ultimoDia = _hoje;

    final bonus = primeiraDoDia ? bonusDiario : 0;
    moedas += partida.moedas + bonus;
    estrelas[licao] = max(estrelas[licao] ?? 0, partida.estrelas);
    licoesJogadas++;
    if (carimbosHoje < carimbosPorDia && carimbos < meta) {
      carimbosHoje++;
      carimbos++;
    }
    partida.dificuldades.forEach(
      (k, v) => dificuldades.update(k, (n) => n + v, ifAbsent: () => v),
    );

    final vistas = licoes[licao].tipo == TipoLicao.festa
        ? partida.exercicios.map((e) => e.figura).whereType<String>()
        : licoes[licao].palavras;
    final novas = vistas.where((p) => !figurinhas.contains(p)).toSet().toList();
    figurinhas.addAll(novas);
    _salvar();

    return ResumoLicao(
      estrelas: partida.estrelas,
      moedas: partida.moedas,
      bonusDoDia: bonus,
      figurinhasNovas: novas,
      carimbos: carimbos,
      meta: meta,
    );
  }

  bool tem(Roupa r) => roupasCompradas.contains(r.id);
  bool usando(Roupa r) => veste[r.lugar] == r.id;

  /// Compra e já veste. Devolve false se faltarem moedas.
  bool comprar(Roupa r) {
    if (tem(r) || moedas < r.preco) return false;
    moedas -= r.preco;
    roupasCompradas.add(r.id);
    veste[r.lugar] = r.id;
    _salvar();
    return true;
  }

  void alternarRoupa(Roupa r) {
    if (!tem(r)) return;
    usando(r) ? veste.remove(r.lugar) : veste[r.lugar] = r.id;
    _salvar();
  }

  void entregarPremio() {
    carimbos = 0;
    premiosEntregues++;
    _salvar();
  }

  /// Apaga o progresso, mantendo só os ajustes do aparelho.
  void zerar() {
    _ler({'temaEscuro': temaEscuro, 'som': som});
    _salvar();
  }
}
