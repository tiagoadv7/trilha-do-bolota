import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../tema.dart';
import '../widgets/cartoes.dart';
import 'inicio_screen.dart';

class PremioTab extends StatelessWidget {
  const PremioTab({super.key});

  String _mensagem(Progresso p) {
    if (p.faltamCarimbos == 0) return 'Você conseguiu! Chame um adulto.';
    if (p.limiteDeHoje) return 'Os carimbos de hoje acabaram. Amanhã tem mais!';
    if (p.faltamCarimbos == 1) return 'Falta só 1 carimbo!';
    return 'Faltam ${p.faltamCarimbos} carimbos.';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Progresso>();
    final mensagem = _mensagem(p);
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 20, 16, folgaDaBarra(context)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Meu prêmio',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: context.texto,
                ),
              ),
              const SizedBox(height: 14),
              CartaoColorido(
                cor: p.faltamCarimbos == 0 ? successColor : primaryColor,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    FaIcon(
                      FontAwesomeIcons.gift,
                      size: 34,
                      color: context.destaque,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      p.premioTexto,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: context.texto,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GridView.count(
                      crossAxisCount: 5,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        for (var i = 0; i < p.meta; i++)
                          _Carimbo(i < p.carimbos),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                mensagem,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: context.texto,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () => context.read<AudioService>().falar(
                    'O seu prêmio é: ${p.premioTexto}. $mensagem',
                  ),
                  icon: const FaIcon(FontAwesomeIcons.volumeHigh, size: 18),
                  label: const Text('Ouvir'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Carimbo extends StatelessWidget {
  final bool cheio;
  const _Carimbo(this.cheio);

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: cheio ? moedaColor : primaryColor.withAlpha(25),
      border: Border.all(
        color: cheio ? moedaColor : context.textoSuave.withAlpha(110),
        width: 2,
      ),
    ),
    child: cheio
        ? const FaIcon(FontAwesomeIcons.solidStar, size: 22, color: tinta)
        : null,
  );
}
