import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum Efeito { acerto, erro, estouro, encaixe, festa }

/// Voz em português e efeitos sonoros. Nunca derruba o app se o aparelho
/// não tiver voz ou áudio: nesse caso a tela mostra a letra por escrito.
class AudioService extends ChangeNotifier {
  AudioService({required this.ligado});

  /// Se o adulto deixou a voz e os sons ligados.
  final bool Function() ligado;

  late final FlutterTts _voz = FlutterTts();
  late final AudioPlayer _efeitos = AudioPlayer();

  bool _temVoz = false;
  bool get temVoz => _temVoz;

  /// A criança consegue ouvir o que o jogo pede?
  bool get podeOuvir => temVoz && ligado();

  Future<void> iniciar() async {
    try {
      // No navegador a lista de vozes chega um pouco depois da página.
      for (var i = 0; i < 5 && !_temVoz; i++) {
        if (i > 0) {
          await Future<void>.delayed(const Duration(milliseconds: 700));
        }
        final disponivel = await _voz.isLanguageAvailable('pt-BR');
        _temVoz = disponivel == true || disponivel == 1;
      }
      if (_temVoz) {
        await _voz.setLanguage('pt-BR');
        // As escalas são diferentes: no celular 0.5 é a fala normal.
        await _voz.setSpeechRate(kIsWeb ? 0.85 : 0.42);
        await _voz.setPitch(1.15);
      }
    } catch (e) {
      debugPrint('Voz indisponível: $e');
      _temVoz = false;
    }
    notifyListeners();
  }

  Future<void> falar(String texto) async {
    if (!podeOuvir) return;
    try {
      await _voz.stop();
      await _voz.speak(texto);
    } catch (e) {
      debugPrint('Falha ao falar: $e');
    }
  }

  Future<void> calar() async {
    if (!_temVoz) return;
    try {
      await _voz.stop();
    } catch (e) {
      debugPrint('Falha ao calar: $e');
    }
  }

  Future<void> tocar(Efeito efeito) async {
    if (!ligado()) return;
    try {
      await _efeitos.stop();
      await _efeitos.play(AssetSource('sons/${efeito.name}.wav'), volume: 0.6);
    } catch (e) {
      debugPrint('Falha no efeito ${efeito.name}: $e');
    }
  }
}
