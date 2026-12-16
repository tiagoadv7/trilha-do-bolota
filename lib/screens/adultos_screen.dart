import 'dart:math';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../dados/conteudo.dart';
import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../tema.dart';
import '../widgets/cartoes.dart';
import 'boas_vindas_screen.dart';

/// Pede uma conta de vezes antes de abrir os ajustes.
Future<void> abrirAreaDosAdultos(BuildContext context) async {
  final liberado = await showDialog<bool>(
    context: context,
    builder: (_) => const _Portao(),
  );
  if (liberado != true || !context.mounted) return;
  await Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const AdultosScreen()));
}

class _Portao extends StatefulWidget {
  const _Portao();

  @override
  State<_Portao> createState() => _PortaoState();
}

class _PortaoState extends State<_Portao> {
  final _sorte = Random();
  late int _a, _b;
  late List<int> _respostas;

  @override
  void initState() {
    super.initState();
    _sortear();
  }

  void _sortear() {
    _a = 3 + _sorte.nextInt(6);
    _b = 4 + _sorte.nextInt(5);
    final r = _a * _b;
    _respostas = [r, r + _a, r - _b, r + 1]..shuffle(_sorte);
  }

  void _responder(int r) {
    if (r == _a * _b) {
      Navigator.of(context).pop(true);
    } else {
      setState(_sortear);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    backgroundColor: context.cartao,
    title: const Text('Só para adultos', textAlign: TextAlign.center),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Quanto é $_a × $_b?', style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final r in _respostas)
              SizedBox(
                width: 100,
                child: Escolha(
                  texto: '$r',
                  ativo: false,
                  centralizado: true,
                  aoTocar: () => _responder(r),
                ),
              ),
          ],
        ),
      ],
    ),
    actionsAlignment: MainAxisAlignment.center,
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Voltar'),
      ),
    ],
  );
}

class AdultosScreen extends StatefulWidget {
  const AdultosScreen({super.key});

  @override
  State<AdultosScreen> createState() => _AdultosScreenState();
}

class _AdultosScreenState extends State<AdultosScreen> {
  late final TextEditingController _nome;
  late final TextEditingController _premio;

  @override
  void initState() {
    super.initState();
    final p = context.read<Progresso>();
    _nome = TextEditingController(text: p.nome);
    _premio = TextEditingController(text: p.premio);
  }

  @override
  void dispose() {
    _nome.dispose();
    _premio.dispose();
    super.dispose();
  }

  Future<void> _zerar() async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: context.cartao,
        title: const Text('Apagar o progresso?'),
        content: const Text(
          'Moedas, estrelas, figurinhas, roupas e carimbos serão apagados. '
          'Não dá para desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: _perigo),
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (sim != true || !mounted) return;
    context.read<Progresso>().zerar();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const BoasVindasScreen()),
      (_) => false,
    );
  }

  Color get _perigo =>
      context.escuro ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C);

  Widget _titulo(String texto) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Text(
      texto,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: context.texto,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<Progresso>();
    final audio = context.watch<AudioService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Área dos adultos')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (p.faltamCarimbos == 0) ...[
                  const SizedBox(height: 12),
                  _cartaoCompleto(p),
                ],
                _titulo('Prêmio combinado'),
                TextField(
                  controller: _premio,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    hintText: 'Ex.: um passeio no parque',
                    prefixIcon: Icon(FontAwesomeIcons.gift, size: 18),
                    counterText: '',
                  ),
                  onChanged: (v) => p.ajustar((p) => p.premio = v),
                ),
                _titulo('Carimbos para ganhar'),
                Row(
                  spacing: 10,
                  children: [
                    for (final n in const [5, 10, 15])
                      Expanded(
                        child: Escolha(
                          texto: '$n',
                          ativo: p.meta == n,
                          centralizado: true,
                          aoTocar: () => p.ajustar((p) => p.meta = n),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Cada lição vale 1 carimbo, até ${Progresso.carimbosPorDia} por dia.',
                  style: TextStyle(fontSize: 15, color: context.textoSuave),
                ),
                _titulo('Nome da criança'),
                TextField(
                  controller: _nome,
                  maxLength: 14,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(FontAwesomeIcons.child, size: 18),
                    counterText: '',
                  ),
                  onChanged: (v) => p.ajustar((p) => p.nome = v),
                ),
                _titulo('Nível'),
                for (var i = 0; i < nomesDosNiveis.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Escolha(
                      texto: nomesDosNiveis[i],
                      ativo: p.nivel == i,
                      aoTocar: () => p.ajustar((p) => p.nivel = i),
                    ),
                  ),
                const SizedBox(height: 10),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile(
                    title: const Text('Voz e sons'),
                    value: p.som,
                    onChanged: (v) {
                      if (!v) audio.calar();
                      p.ajustar((p) => p.som = v);
                    },
                  ),
                ),
                const SizedBox(height: 20),
                _comoEstaIndo(p, audio),
                const SizedBox(height: 20),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: _perigo),
                  onPressed: _zerar,
                  icon: const FaIcon(FontAwesomeIcons.trashCan, size: 16),
                  label: const Text('Apagar o progresso'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cartaoCompleto(Progresso p) => CartaoColorido(
    cor: moedaColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'O cartão está completo. Hora de entregar: ${p.premioTexto}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: context.texto,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: p.entregarPremio,
          child: const Text('Já entreguei'),
        ),
      ],
    ),
  );

  Widget _comoEstaIndo(Progresso p, AudioService audio) {
    final treinar = p.paraTreinar;
    return CartaoColorido(
      cor: primaryColor,
      child: DefaultTextStyle.merge(
        style: TextStyle(fontSize: 16, height: 1.5, color: context.texto),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Como está indo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Paradas concluídas: ${p.estrelas.length} de ${licoes.length}',
            ),
            Text('Lições jogadas: ${p.licoesJogadas}'),
            Text('Prêmios entregues: ${p.premiosEntregues}'),
            Text(
              treinar.isEmpty
                  ? 'Ainda não há erros para mostrar.'
                  : 'Vale treinar juntos: ${treinar.join(', ')}',
            ),
            if (!audio.temVoz)
              const Text(
                'Este aparelho não tem voz em português. O app mostra a letra '
                'na tela quando a criança precisaria ouvir.',
              ),
          ],
        ),
      ),
    );
  }
}
