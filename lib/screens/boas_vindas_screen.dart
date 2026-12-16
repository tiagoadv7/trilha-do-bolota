import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../models/progresso.dart';
import '../services/audio_service.dart';
import '../tema.dart';
import '../widgets/cartoes.dart';
import '../widgets/desenhos.dart';
import 'inicio_screen.dart';

/// Primeira abertura: um adulto informa o nome e o nível.
class BoasVindasScreen extends StatefulWidget {
  const BoasVindasScreen({super.key});

  @override
  State<BoasVindasScreen> createState() => _BoasVindasScreenState();
}

class _BoasVindasScreenState extends State<BoasVindasScreen> {
  final _nome = TextEditingController();
  int _nivel = 0;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _comecar() {
    final nome = _nome.text.trim();
    context.read<Progresso>().ajustar((p) {
      p.nome = nome;
      p.nivel = _nivel;
      p.iniciado = true;
    });
    context.read<AudioService>().falar(
      'Oi${nome.isEmpty ? '' : ', $nome'}! Eu sou o Bolota! '
      'Toque na bolinha que está pulando para brincar.',
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const InicioScreen()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: Bolota(tamanho: 140, feliz: true)),
                const SizedBox(height: 16),
                Text(
                  'Trilha do Bolota',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: context.texto,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Jogos de letras e sílabas com prêmios de verdade. '
                  'Um adulto preenche esta parte.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: context.textoSuave),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _nome,
                  maxLength: 14,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nome da criança',
                    prefixIcon: Icon(FontAwesomeIcons.child, size: 20),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Como está com as letras?',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: context.texto,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < nomesDosNiveis.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Escolha(
                      texto: nomesDosNiveis[i],
                      ativo: _nivel == i,
                      aoTocar: () => setState(() => _nivel = i),
                    ),
                  ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _comecar,
                  icon: const Icon(FontAwesomeIcons.play, size: 18),
                  label: const Text('Vamos brincar!'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
