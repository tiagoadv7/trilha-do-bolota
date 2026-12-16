import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dados/conteudo.dart';
import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../tema.dart';
import '../widgets/desenhos.dart';
import 'inicio_screen.dart';

class RoupasTab extends StatelessWidget {
  const RoupasTab({super.key});

  void _tocar(BuildContext context, Roupa r) {
    final p = context.read<Progresso>();
    final audio = context.read<AudioService>();
    if (p.tem(r)) {
      p.alternarRoupa(r);
      audio.tocar(Efeito.encaixe);
      return;
    }
    if (p.comprar(r)) {
      audio.tocar(Efeito.festa);
      audio.falar('Oba! ${r.nome} no guarda-roupa!');
      return;
    }
    final falta = r.preco - p.moedas;
    final aviso =
        '${falta == 1 ? 'Falta 1 moeda' : 'Faltam $falta moedas'}. '
        'Jogue mais uma lição!';
    audio.tocar(Efeito.erro);
    audio.falar(aviso);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 44),
          duration: const Duration(seconds: 2),
          content: Text(aviso, style: const TextStyle(fontSize: 16)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Progresso>();
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Roupas do Bolota',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: context.texto,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: primaryColor.withAlpha(45),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Bolota(tamanho: 170, veste: p.veste, feliz: true),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, folgaDaBarra(context)),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 210,
              mainAxisExtent: 172,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: roupas.length,
            itemBuilder: (context, i) => _cartao(context, p, roupas[i]),
          ),
        ),
      ],
    );
  }

  Widget _cartao(BuildContext context, Progresso p, Roupa r) {
    final usando = p.usando(r);
    final (String estado, Color fundo, Color cor) = switch (r) {
      _ when usando => ('Usando', context.fundoCerto, context.texto),
      _ when p.tem(r) => ('Vestir', primaryColor.withAlpha(60), context.texto),
      _ when p.moedas >= r.preco => ('${r.preco} moedas', moedaColor, tinta),
      _ => (
        '${r.preco} moedas',
        context.textoSuave.withAlpha(40),
        context.texto,
      ),
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: usando ? successColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () => _tocar(context, r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Bolota(tamanho: 78, veste: {r.lugar: r.id}),
            const SizedBox(height: 6),
            Text(
              r.nome,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: context.texto,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: fundo,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                estado,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: cor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
