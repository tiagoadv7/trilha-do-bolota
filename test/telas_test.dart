import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_do_bolota/dados/conteudo.dart';
import 'package:trilha_do_bolota/main.dart';
import 'package:trilha_do_bolota/models/partida.dart';
import 'package:trilha_do_bolota/models/progresso.dart';
import 'package:trilha_do_bolota/screens/licao_screen.dart';
import 'package:trilha_do_bolota/screens/resultado_screen.dart';
import 'package:trilha_do_bolota/services/audio_service.dart';
import 'package:trilha_do_bolota/tema.dart';
import 'package:trilha_do_bolota/widgets/pecas.dart';
import 'package:trilha_do_bolota/widgets/seta.dart';

class AudioFalso extends AudioService {
  AudioFalso() : super(ligado: () => true);
  final falas = <String>[];

  @override
  bool get temVoz => true;
  @override
  Future<void> iniciar() async {}
  @override
  Future<void> falar(String texto) async => falas.add(texto);
  @override
  Future<void> calar() async {}
  @override
  Future<void> tocar(Efeito efeito) async {}
}

// Há animações que não param, então pumpAndSettle nunca terminaria.
Future<void> esperar(WidgetTester t, [int ms = 600]) async {
  for (var i = 0; i < ms ~/ 50; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  late Progresso progresso;
  late AudioFalso audio;

  Future<void> preparar(WidgetTester t, Size tela) async {
    t.view.physicalSize = tela;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    progresso = Progresso(await SharedPreferences.getInstance());
    audio = AudioFalso();
  }

  for (final tela in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(1024, 768),
  ]) {
    testWidgets('do começo às quatro abas em $tela', (t) async {
      await preparar(t, tela);
      await t.pumpWidget(TrilhaApp(progresso: progresso, audio: audio));
      await esperar(t, 2000);

      await t.enterText(find.byType(TextField), 'Bernardo');
      await t.ensureVisible(find.text('Vamos brincar!'));
      await t.tap(find.text('Vamos brincar!'));
      await esperar(t);
      expect(find.text('Oi, Bernardo!'), findsOneWidget);
      expect(audio.falas.last, contains('Oi, Bernardo!'));

      for (final (aba, titulo) in const [
        ('Álbum', 'Meu álbum'),
        ('Roupas', 'Roupas do Bolota'),
        ('Prêmio', 'Meu prêmio'),
      ]) {
        await t.tap(find.text(aba));
        await esperar(t);
        expect(find.text(titulo).hitTestable(), findsOneWidget);
      }

      await t.tap(find.byTooltip('Tema escuro'));
      await esperar(t);
      expect(progresso.temaEscuro, isTrue);
      await t.tap(find.text('Trilha'));
      await esperar(t);
      await t.tap(find.byKey(const ValueKey('parada-0')));
      await esperar(t);
      expect(find.byType(LicaoScreen), findsOneWidget);
    });

    testWidgets('joga todas as lições na tela em $tela', (t) async {
      await preparar(t, tela);
      progresso.ajustar((p) {
        p.iniciado = true;
        p.nivel = 2;
      });
      for (var indice = 0; indice < licoes.length; indice++) {
        await t.pumpWidget(
          MultiProvider(
            key: ValueKey(indice),
            providers: [
              ChangeNotifierProvider<Progresso>.value(value: progresso),
              ChangeNotifierProvider<AudioService>.value(value: audio),
            ],
            child: MaterialApp(
              theme: criarTema(Brightness.light),
              home: LicaoScreen(indice: indice, sorte: Random(indice)),
            ),
          ),
        );
        await esperar(t);
        // O mesmo sorteio diz quais são as respostas.
        final espelho = Partida(
          GeradorDeLicao(nivel: 2, sorte: Random(indice)).gerar(licoes[indice]),
        );
        while (true) {
          while (!espelho.resolvido) {
            final i = List.generate(
              espelho.atual.opcoes.length,
              (i) => i,
            ).firstWhere(espelho.ehResposta);
            final alvo = espelho.atual.tipo == TipoExercicio.balao
                ? find.byWidgetPredicate((w) => w is Balao && w.indice == i)
                : find.byType(Peca).at(i);
            await t.ensureVisible(alvo);
            await t.pump(const Duration(milliseconds: 50));
            await t.tap(alvo);
            espelho.tocar(i);
            await esperar(t, 300);
          }
          expect(audio.falas.last, contains('Clique em continuar'));
          expect(find.byType(SetaGuia), findsOneWidget);
          await t.tap(find.text('Continuar'));
          await esperar(t);
          if (espelho.ultimo) break;
          espelho.avancar();
        }
        expect(find.byType(ResultadoScreen), findsOneWidget);
        // Visível sem precisar rolar.
        expect(find.text('Voltar para a trilha').hitTestable(), findsOneWidget);
        expect(progresso.estrelas[indice], 3);
      }
      expect(progresso.figurinhas.length, palavras.length);
    });
  }

  testWidgets('errar avisa, depois ajuda, e a criança ainda acerta', (t) async {
    await preparar(t, const Size(390, 844));
    progresso.ajustar((p) => p.nivel = 2);
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<Progresso>.value(value: progresso),
          ChangeNotifierProvider<AudioService>.value(value: audio),
        ],
        child: MaterialApp(
          theme: criarTema(Brightness.light),
          home: LicaoScreen(indice: 0, sorte: Random(3)),
        ),
      ),
    );
    final ex = GeradorDeLicao(
      nivel: 2,
      sorte: Random(3),
    ).gerar(licoes[0]).first;
    await t.tap(find.text(ex.opcoes.firstWhere((o) => o != ex.certo)));
    await esperar(t);
    expect(find.text('Quase! Tente mais uma vez.'), findsOneWidget);
    await esperar(t, 2600);
    expect(find.text('Quase! Tente mais uma vez.'), findsNothing);
    await t.tap(find.text(ex.certo));
    await esperar(t);
    expect(find.text('+1 moeda'), findsOneWidget);

    // Se a criança ficar parada, ouve o convite de novo.
    final antes = audio.falas.length;
    await esperar(t, 9500);
    expect(audio.falas.length, antes + 1);
    expect(audio.falas.last, 'Clique em continuar!');
  });

  testWidgets('área dos adultos só abre com a conta certa', (t) async {
    await preparar(t, const Size(390, 844));
    progresso.ajustar((p) {
      p.iniciado = true;
      p.meta = 5;
      p.carimbos = 5;
    });
    await t.pumpWidget(TrilhaApp(progresso: progresso, audio: audio));
    await esperar(t, 2000);
    await t.tap(find.byTooltip('Área dos adultos'));
    await esperar(t);

    (int, int) conta() {
      final texto = t.widget<Text>(find.textContaining('Quanto é')).data!;
      final n = RegExp(r'\d+').allMatches(texto).map((m) => m[0]!).toList();
      return (int.parse(n[0]), int.parse(n[1]));
    }

    var (a, b) = conta();
    await t.tap(find.text('${a * b + 1}'));
    await esperar(t);
    expect(find.text('Só para adultos'), findsOneWidget);
    (a, b) = conta();
    await t.tap(find.text('${a * b}'));
    await esperar(t);
    expect(find.text('Área dos adultos'), findsOneWidget);

    await t.tap(find.text('Já entreguei'));
    await esperar(t);
    expect(progresso.premiosEntregues, 1);

    await t.ensureVisible(find.text('Apagar o progresso'));
    await esperar(t);
    await t.tap(find.text('Apagar o progresso'));
    await esperar(t);
    await t.tap(find.text('Apagar'));
    await esperar(t);
    expect(find.text('Vamos brincar!'), findsOneWidget);
    expect(progresso.premiosEntregues, 0);
  });
}
