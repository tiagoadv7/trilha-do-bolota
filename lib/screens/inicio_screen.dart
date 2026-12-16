import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../widgets/barra_inferior.dart';
import '../widgets/cartoes.dart';
import '../widgets/desenhos.dart';
import 'adultos_screen.dart';
import 'album_tab.dart';
import 'premio_tab.dart';
import 'roupas_tab.dart';
import 'trilha_tab.dart';

/// Espaço no fim das abas para o conteúdo não ficar atrás da barra.
double folgaDaBarra(BuildContext context) =>
    BarraInferior.altura + 48 + MediaQuery.viewPaddingOf(context).bottom;

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  static const _abas = [
    ItemDaBarra(FontAwesomeIcons.route, 'Trilha'),
    ItemDaBarra(FontAwesomeIcons.images, 'Álbum'),
    ItemDaBarra(FontAwesomeIcons.shirt, 'Roupas'),
    ItemDaBarra(FontAwesomeIcons.gift, 'Prêmio'),
  ];
  static const _telas = [TrilhaTab(), AlbumTab(), RoupasTab(), PremioTab()];
  int _aba = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Progresso>();
    final nome = p.nome.trim();
    return Scaffold(
      // O conteúdo passa por trás dos cantos arredondados do topo e da barra.
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Bolota(tamanho: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                nome.isEmpty ? 'Oi!' : 'Oi, $nome!',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Moedas(p.moedas),
          IconButton(
            icon: Icon(p.temaEscuro ? Icons.light_mode : Icons.dark_mode),
            tooltip: p.temaEscuro ? 'Tema claro' : 'Tema escuro',
            onPressed: () => p.ajustar((p) => p.temaEscuro = !p.temaEscuro),
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Área dos adultos',
            onPressed: () => abrirAreaDosAdultos(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Builder(
        builder: (context) {
          final topo = MediaQuery.paddingOf(context).top;
          return IndexedStack(
            index: _aba,
            children: [
              for (final (i, tela) in _telas.indexed)
                // A trilha cuida do próprio espaço para o verde ir até o topo.
                i == 0
                    ? tela
                    : Padding(
                        padding: EdgeInsets.only(top: topo),
                        child: tela,
                      ),
            ],
          );
        },
      ),
      bottomNavigationBar: BarraInferior(
        itens: _abas,
        selecionado: _aba,
        aoTocar: (i) {
          setState(() => _aba = i);
          context.read<AudioService>().falar(_abas[i].nome);
        },
      ),
    );
  }
}
