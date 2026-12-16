/// Palavras do jogo, já separadas em sílabas.
const Map<String, List<String>> silabasPorPalavra = {
  'AVIÃO': ['A', 'VI', 'ÃO'],
  'ESTRELA': ['ES', 'TRE', 'LA'],
  'IGLU': ['I', 'GLU'],
  'OVO': ['O', 'VO'],
  'UVA': ['U', 'VA'],
  'BOLA': ['BO', 'LA'],
  'BOLO': ['BO', 'LO'],
  'PATO': ['PA', 'TO'],
  'PIPA': ['PI', 'PA'],
  'MALA': ['MA', 'LA'],
  'MAPA': ['MA', 'PA'],
  'LATA': ['LA', 'TA'],
  'LUA': ['LU', 'A'],
  'SAPO': ['SA', 'PO'],
  'SINO': ['SI', 'NO'],
  'GATO': ['GA', 'TO'],
  'CASA': ['CA', 'SA'],
  'COPO': ['CO', 'PO'],
  'DADO': ['DA', 'DO'],
  'VELA': ['VE', 'LA'],
};

final List<String> palavras = silabasPorPalavra.keys.toList(growable: false);

/// As cinco primeiras palavras são das lições de vogais e têm sílabas
/// difíceis (GLU, TRE), por isso ficam fora dos jogos de montar.
final List<String> palavrasDeMontar = palavras.sublist(5);

const List<String> vogais = ['A', 'E', 'I', 'O', 'U'];

enum TipoLicao { vogais, familia, festa }

class Licao {
  final String letra;
  final String nome;
  final TipoLicao tipo;

  /// Letras ou sílabas treinadas na lição.
  final List<String> alvos;
  final List<String> palavras;

  const Licao(this.letra, this.nome, this.tipo, this.alvos, this.palavras);
}

const List<Licao> licoes = [
  Licao(
    'A',
    'A, E e I',
    TipoLicao.vogais,
    ['A', 'E', 'I'],
    ['AVIÃO', 'ESTRELA', 'IGLU'],
  ),
  Licao('O', 'O e U', TipoLicao.vogais, ['O', 'U'], ['OVO', 'UVA']),
  Licao(
    'B',
    'Família do B',
    TipoLicao.familia,
    ['BA', 'BE', 'BI', 'BO', 'BU'],
    ['BOLA', 'BOLO'],
  ),
  Licao(
    'P',
    'Família do P',
    TipoLicao.familia,
    ['PA', 'PE', 'PI', 'PO', 'PU'],
    ['PATO', 'PIPA'],
  ),
  Licao(
    'M',
    'Família do M',
    TipoLicao.familia,
    ['MA', 'ME', 'MI', 'MO', 'MU'],
    ['MALA', 'MAPA'],
  ),
  Licao(
    'L',
    'Família do L',
    TipoLicao.familia,
    ['LA', 'LE', 'LI', 'LO', 'LU'],
    ['LATA', 'LUA'],
  ),
  Licao(
    'S',
    'Família do S',
    TipoLicao.familia,
    ['SA', 'SE', 'SI', 'SO', 'SU'],
    ['SAPO', 'SINO'],
  ),
  Licao(
    'GC',
    'G e C',
    TipoLicao.familia,
    ['GA', 'GO', 'GU', 'CA', 'CO'],
    ['GATO', 'CASA', 'COPO'],
  ),
  Licao(
    'DV',
    'D e V',
    TipoLicao.familia,
    ['DA', 'DE', 'DI', 'DO', 'DU', 'VA', 'VE', 'VI', 'VO', 'VU'],
    ['DADO', 'VELA'],
  ),
  Licao('ABC', 'Grande festa', TipoLicao.festa, [
    'BA',
    'PA',
    'MA',
    'LA',
    'SA',
  ], []),
];

enum Lugar { cabeca, rosto, pescoco, costas }

class Roupa {
  final String id;
  final String nome;
  final int preco;
  final Lugar lugar;
  const Roupa(this.id, this.nome, this.preco, this.lugar);
}

const List<Roupa> roupas = [
  Roupa('bone', 'Boné', 15, Lugar.cabeca),
  Roupa('oculos', 'Óculos', 20, Lugar.rosto),
  Roupa('cachecol', 'Cachecol', 25, Lugar.pescoco),
  Roupa('flor', 'Flor', 30, Lugar.cabeca),
  Roupa('coroa', 'Coroa', 50, Lugar.cabeca),
  Roupa('capa', 'Capa', 60, Lugar.costas),
];
