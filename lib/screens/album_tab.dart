import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dados/conteudo.dart';
import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../tema.dart';
import '../widgets/desenhos.dart';
import 'inicio_screen.dart';

class AlbumTab extends StatelessWidget {
  const AlbumTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Progresso>();
    final tem = p.figurinhas.length;
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meu álbum',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: context.texto,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tem == palavras.length
                      ? 'Álbum completo!'
                      : 'Você tem $tem de ${palavras.length}. '
                            'Cada lição traz figurinhas novas.',
                  style: TextStyle(fontSize: 16, color: context.textoSuave),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: tem / palavras.length,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(5),
                  color: primaryColor,
                  backgroundColor: primaryColor.withAlpha(40),
                  semanticsLabel: 'Figurinhas do álbum',
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, folgaDaBarra(context)),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 140,
              mainAxisExtent: 130,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: palavras.length,
            itemBuilder: (context, i) => p.figurinhas.contains(palavras[i])
                ? _Figurinha(palavras[i])
                : const _Falta(),
          ),
        ),
      ],
    );
  }
}

class _Falta extends StatelessWidget {
  const _Falta();

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: primaryColor.withAlpha(context.escuro ? 35 : 28),
    child: Semantics(
      label: 'Figurinha que falta',
      excludeSemantics: true,
      child: Center(
        child: Text(
          '?',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: context.textoSuave,
          ),
        ),
      ),
    ),
  );
}

class _Figurinha extends StatelessWidget {
  final String palavra;
  const _Figurinha(this.palavra);

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.read<AudioService>().falar(palavra.toLowerCase()),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Figura(palavra, tamanho: 72),
          const SizedBox(height: 6),
          Text(
            palavra,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: context.texto,
            ),
          ),
        ],
      ),
    ),
  );
}
