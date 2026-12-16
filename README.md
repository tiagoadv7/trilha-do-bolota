# Trilha do Bolota

Jogo em Flutter para crianças pequenas aprenderem letras, sílabas e as primeiras palavras, com recompensas no app e um prêmio de verdade combinado com a família.

## Como funciona

- **Trilha** com 10 paradas, das vogais à leitura de palavras. Cada lição tem 6 jogos curtos: ouvir e tocar, estourar balões, achar a letra inicial, ler a palavra e montar com sílabas.
- **Sem castigo:** errar não tira nada. Depois de dois erros, a resposta certa começa a pulsar.
- **Recompensas:** moedas para vestir o Bolota, estrelas, figurinhas no álbum e carimbos que levam ao prêmio da família. Cada lição vale um carimbo, até 3 por dia.
- **Área dos adultos**, atrás de uma conta de multiplicação: prêmio, meta, nível, sons e o que vale treinar.
- Tema claro e escuro. O progresso fica só no aparelho, sem conta e sem servidor.

A voz usa o sintetizador do próprio aparelho. Se não houver voz em português, o app mostra a letra por escrito.

## Rodar

Requer Flutter 3.38.1 ou mais novo.

```sh
flutter pub get
flutter run
```

Testes: `flutter analyze` e `flutter test`.

## Gerar o APK

```sh
flutter build apk --release
```

O GitHub Actions também gera um APK a cada envio para a `main` (em **Actions → Artifacts**) e cria uma Release quando uma tag `v*.*.*` é enviada. Para que as versões novas instalem por cima das antigas, configure os segredos de assinatura descritos em [`.github/workflows/app.yml`](.github/workflows/app.yml).

## Organização

| Pasta | Conteúdo |
| --- | --- |
| `lib/dados` | palavras, lições, roupas e desenhos em SVG |
| `lib/models` | regras do jogo (`partida.dart`) e recompensas (`progresso.dart`) |
| `lib/services` | voz e efeitos sonoros |
| `lib/screens`, `lib/widgets` | telas e componentes |

Para incluir uma palavra, acrescente as sílabas em `lib/dados/conteudo.dart` e o desenho em `lib/dados/figuras.dart`; os testes avisam se faltar algo.
