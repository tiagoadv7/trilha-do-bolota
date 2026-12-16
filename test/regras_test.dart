import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_do_bolota/dados/conteudo.dart';
import 'package:trilha_do_bolota/dados/figuras.dart';
import 'package:trilha_do_bolota/models/partida.dart';
import 'package:trilha_do_bolota/models/progresso.dart';

/// Joga a lição inteira acertando tudo, como uma criança que já sabe.
Partida jogarSemErros(Licao licao, {int nivel = 0, int semente = 1}) {
  final partida = Partida(
    GeradorDeLicao(nivel: nivel, sorte: Random(semente)).gerar(licao),
  );
  while (true) {
    while (!partida.resolvido) {
      final i = List.generate(
        partida.atual.opcoes.length,
        (i) => i,
      ).firstWhere(partida.ehResposta);
      partida.tocar(i);
    }
    if (partida.ultimo) return partida;
    partida.avancar();
  }
}

void main() {
  group('Conteúdo', () {
    test('toda palavra tem desenho e sílabas que formam a palavra', () {
      for (final p in palavras) {
        expect(figuras[p], isNotNull, reason: 'sem desenho: $p');
        expect(silabasPorPalavra[p]!.join(), p);
      }
      for (final l in licoes) {
        expect(palavras, containsAll(l.palavras), reason: l.nome);
      }
    });

    test('toda roupa da loja tem desenho', () {
      final nomes = partesDoBolota.map((p) => p.$1).toSet();
      for (final r in roupas) {
        expect(nomes, contains(r.id));
      }
    });
  });

  group('Lições', () {
    test('todas podem ser concluídas em todos os níveis e sorteios', () {
      for (final licao in licoes) {
        for (var nivel = 0; nivel < 3; nivel++) {
          for (var semente = 0; semente < 60; semente++) {
            final p = jogarSemErros(licao, nivel: nivel, semente: semente);
            expect(p.exercicios.length, 6);
            expect(p.estrelas, 3);
            expect(p.moedas, 12);
            for (final e in p.exercicios) {
              final repetePodeSer =
                  e.tipo == TipoExercicio.balao ||
                  e.tipo == TipoExercicio.montar;
              if (!repetePodeSer) {
                expect(e.opcoes.toSet().length, nivel + 2);
              }
            }
          }
        }
      }
    });

    test('erro não trava, reduz moedas e liga a ajuda no segundo', () {
      final partida = Partida(const [
        Exercicio(
          tipo: TipoExercicio.ouvir,
          certo: 'A',
          opcoes: ['E', 'A', 'I'],
          pergunta: '',
          fala: '',
        ),
      ]);
      expect(partida.tocar(0), Resultado.errou);
      expect(partida.darAjuda, isFalse);
      expect(partida.tocar(0), Resultado.ignorado);
      expect(partida.tocar(2), Resultado.errou);
      expect(partida.darAjuda, isTrue);
      expect(partida.tocar(1), Resultado.acertou);
      expect(partida.moedas, 1);
      expect(partida.estrelas, 2);
      expect(partida.dificuldades, {'A': 2});
    });
  });

  group('Recompensas', () {
    late DateTime hoje;
    late Progresso p;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      hoje = DateTime(2026, 1, 10, 9);
      p = Progresso(await SharedPreferences.getInstance(), agora: () => hoje);
    });

    test('bônus uma vez por dia e no máximo 3 carimbos por dia', () {
      final resumos = [
        for (var i = 0; i < 4; i++) p.concluir(i, jogarSemErros(licoes[i])),
      ];
      expect(resumos.map((r) => r.bonusDoDia), [10, 0, 0, 0]);
      expect(p.moedas, 4 * 12 + 10);
      expect(p.carimbos, 3);
      expect(p.limiteDeHoje, isTrue);

      hoje = DateTime(2026, 1, 11, 9);
      expect(p.limiteDeHoje, isFalse);
      expect(p.concluir(4, jogarSemErros(licoes[4])).bonusDoDia, 10);
      expect(p.carimbos, 4);
    });

    test('cartão completo leva ao prêmio e recomeça', () {
      p.ajustar((p) => p.meta = 5);
      ResumoLicao? ultimo;
      for (var i = 0; i < 5; i++) {
        hoje = DateTime(2026, 1, 10 + i);
        ultimo = p.concluir(i, jogarSemErros(licoes[i]));
      }
      expect(ultimo!.cartaoCompleto, isTrue);
      p.entregarPremio();
      expect(p.carimbos, 0);
      expect(p.premiosEntregues, 1);
    });

    test('trilha abre uma parada por vez e o álbum se completa', () {
      expect(p.liberada(1), isFalse);
      for (var i = 0; i < licoes.length; i++) {
        expect(p.paradaAtual, i);
        p.concluir(i, jogarSemErros(licoes[i]));
      }
      expect(p.figurinhas, palavras.toSet());
    });

    test('compra só com moedas suficientes e veste na hora', () {
      final bone = roupas.first;
      expect(p.comprar(bone), isFalse);
      p.moedas = bone.preco;
      expect(p.comprar(bone), isTrue);
      expect(p.moedas, 0);
      expect(p.usando(bone), isTrue);
      expect(p.comprar(bone), isFalse);
      p.alternarRoupa(bone);
      expect(p.usando(bone), isFalse);
    });

    test('tudo volta igual ao reabrir o app; zerar apaga', () async {
      p.ajustar((p) {
        p.nome = 'Lia';
        p.iniciado = true;
        p.temaEscuro = true;
        p.moedas = 100;
      });
      p.concluir(0, jogarSemErros(licoes[0]));
      p.comprar(roupas[4]);
      final prefs = await SharedPreferences.getInstance();

      final q = Progresso(prefs, agora: () => hoje);
      expect(q.nome, 'Lia');
      expect(q.moedas, p.moedas);
      expect(q.estrelas, {0: 3});
      expect(q.veste, p.veste);
      expect(q.figurinhas, p.figurinhas);

      q.zerar();
      final r = Progresso(prefs, agora: () => hoje);
      expect(r.iniciado, isFalse);
      expect(r.moedas, 0);
      expect(r.estrelas, isEmpty);
      expect(r.temaEscuro, isTrue);
    });
  });
}
