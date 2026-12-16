import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'models/progresso.dart';
import 'screens/splash_screen.dart';
import 'services/audio_service.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progresso = await Progresso.carregar();
  final audio = AudioService(ligado: () => progresso.som);
  audio.iniciar();
  runApp(TrilhaApp(progresso: progresso, audio: audio));
}

class TrilhaApp extends StatelessWidget {
  final Progresso progresso;
  final AudioService audio;
  const TrilhaApp({super.key, required this.progresso, required this.audio});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: progresso),
      ChangeNotifierProvider.value(value: audio),
    ],
    child: Selector<Progresso, bool>(
      selector: (_, p) => p.temaEscuro,
      builder: (_, escuro, _) => MaterialApp(
        title: 'Trilha do Bolota',
        debugShowCheckedModeBanner: false,
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('pt', 'BR')],
        themeMode: escuro ? ThemeMode.dark : ThemeMode.light,
        theme: criarTema(Brightness.light),
        darkTheme: criarTema(Brightness.dark),
        home: const SplashScreen(),
      ),
    ),
  );
}
