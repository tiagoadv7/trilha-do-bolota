import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../tema.dart';
import '../widgets/animacoes.dart';
import '../widgets/cartoes.dart';
import '../widgets/desenhos.dart';

class ResultadoScreen extends StatefulWidget {
  final ResumoLicao resumo;
  const ResultadoScreen({super.key, required this.resumo});

  @override
  State<ResultadoScreen> createState() => _ResultadoScreenState();
}

class _ResultadoScreenState extends State<ResultadoScreen> {
  late final String _parabens;

  @override
  void initState() {
    super.initState();
    final nome = context.read<Progresso>().nome.trim();
    _parabens = 'Parabéns${nome.isEmpty ? '' : ', $nome'}!';
    context.read<AudioService>()
      ..tocar(Efeito.festa)
      ..falar(
        widget.resumo.cartaoCompleto
            ? 'Você completou o cartão! Chame um adulto para ganhar o seu prêmio!'
            : '$_parabens Você terminou a lição!',
      );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.resumo;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.elasticOut,
                      builder: (_, t, child) =>
                          Transform.scale(scale: t, child: child),
                      child: Estrelas(r.estrelas, tamanho: 54),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: Flutuante(
                      child: Bolota(
                        tamanho: 150,
                        veste: context.watch<Progresso>().veste,
                        feliz: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    r.cartaoCompleto
                        ? 'Cartão completo! Chame um adulto!'
                        : _parabens,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: context.texto,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CartaoColorido(
                    cor: successColor,
                    child: Column(
                      children: [
                        _linha('Moedas', '+${r.moedas}'),
                        if (r.bonusDoDia > 0)
                          _linha('Primeira lição do dia', '+${r.bonusDoDia}'),
                        _linha('Carimbos', '${r.carimbos} de ${r.meta}'),
                      ],
                    ),
                  ),
                  if (r.figurinhasNovas.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Figurinhas novas no álbum',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.texto,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final f in r.figurinhasNovas)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Figura(f, tamanho: 62),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 26),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Voltar para a trilha'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _linha(String nome, String valor) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            nome,
            style: TextStyle(fontSize: 17, color: context.texto),
          ),
        ),
        Text(
          valor,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: context.texto,
          ),
        ),
      ],
    ),
  );
}
