import 'analysis.dart';

/// What each cell of a creature is made of.
enum Cell { none, ink, body, shade, accent, white, eye, tongue }

/// The creature that lives in a code. The same content always gives the same one, and the verdict
/// decides its temper: tame, shifty or with fangs. Its eyes are the corner squares of a QR code.
class Creature {
  Creature(String content, this.temper) {
    _random = _Random(content);
    colors = _random.pick(_palettes[temper]!);
    _build();
  }

  static const size = 24;

  /// Null for what is neither good nor bad, such as a text.
  final RiskLevel? temper;

  /// Body, shade and accent.
  late final (int, int, int) colors;

  late final _Random _random;
  final _cells = List.filled(size * size, Cell.none);

  Cell at(int x, int y) => x < 0 || y < 0 || x >= size || y >= size ? Cell.none : _cells[y * size + x];

  void _set(int x, int y, Cell cell) {
    if (x >= 0 && y >= 0 && x < size && y < size) _cells[y * size + x] = cell;
  }

  void _mirror(int x, int y, Cell cell) {
    _set(x, y, cell);
    _set(size - 1 - x, y, cell);
  }

  void _build() {
    // Body: how far each row reaches from the middle
    final widths = _random.pick(_bodies);
    for (var i = 0; i < widths.length; i++) {
      for (var x = 12 - widths[i]; x < 12; x++) {
        _mirror(x, 4 + i, Cell.body);
      }
    }
    _stamp(_random.pick(_heads[temper]!), 1);
    _stamp(_random.pick(_feet), 21);

    // Spots, like the data of a code
    for (var y = 5; y < 21; y++) {
      for (var x = 1; x < 12; x++) {
        if (at(x, y) == Cell.body && _random.next(100) < 22) _mirror(x, y, Cell.shade);
      }
    }

    // Outline
    final solid = [for (final cell in _cells) cell != Cell.none];
    bool isSolid(int x, int y) => x >= 0 && y >= 0 && x < size && y < size && solid[y * size + x];
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        if (isSolid(x, y)) continue;
        if (isSolid(x - 1, y) || isSolid(x + 1, y) || isSolid(x, y - 1) || isSolid(x, y + 1)) _set(x, y, Cell.ink);
      }
    }
    _mouth();
  }

  /// Rows of the left half, mirrored to the right.
  void _stamp(List<String> rows, int top) {
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final cell = switch (rows[y][x]) { '#' => Cell.body, 'o' => Cell.accent, _ => null };
        if (cell != null) _mirror(x, top + y, cell);
      }
    }
  }

  void _mouth() {
    final rows = _random.pick(_mouths[temper]!);
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final cell = switch (rows[y][x]) {
          '#' => Cell.ink,
          'w' => Cell.white,
          't' => Cell.tongue,
          _ => null,
        };
        if (cell != null) _set(5 + x, 15 + y, cell);
      }
    }
  }

  /// The cells of the eyes. [look] moves the pupils one cell, and [isBlinking] closes them.
  Iterable<(int, int, Cell)> eyes({(int, int) look = (0, 0), bool isBlinking = false}) sync* {
    for (final (side, left) in const [(0, 4), (1, 13)]) {
      for (var y = 0; y < 7; y++) {
        for (var x = 0; x < 7; x++) {
          final isRing = x == 0 || y == 0 || x == 6 || y == 6;
          final (px, py) = (x - 3 - look.$1, y - 3 - look.$2);
          var cell = isRing
              ? Cell.ink
              : px.abs() <= 1 && py.abs() <= 1
                  ? (px == -1 && py == -1 && temper != RiskLevel.dangerous ? Cell.white : Cell.ink)
                  : temper == RiskLevel.dangerous
                      ? Cell.eye
                      : Cell.white;
          // Angry brows lean towards the nose; the shifty one closes one eye a little
          final inner = side == 0 ? x : 6 - x;
          final lid = isBlinking
              ? 5
              : switch (temper) {
                  RiskLevel.dangerous => (inner + 1) ~/ 2,
                  RiskLevel.warning when side == 1 => 3,
                  _ => 0,
                };
          if (!isRing && y < lid) cell = Cell.shade;
          if (!isRing && y == lid && lid > 0) cell = Cell.ink;
          yield (left + x, 7 + y, cell);
        }
      }
    }
  }
}

/// Small and repeatable: String.hashCode may change between versions.
class _Random {
  _Random(String seed) {
    for (final unit in seed.codeUnits) {
      _state = ((_state ^ unit) * 16777619) & 0xFFFFFFFF;
    }
  }

  int _state = 2166136261;

  int next(int max) {
    _state = (_state * 1664525 + 1013904223) & 0xFFFFFFFF;
    return (_state >> 16) % max;
  }

  T pick<T>(List<T> options) => options[next(options.length)];
}

const _bodies = [
  [8, 10, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 10, 8],
  [5, 7, 9, 10, 10, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11],
  [6, 8, 9, 9, 9, 9, 9, 10, 10, 11, 11, 11, 11, 11, 11, 10, 8],
  [9, 11, 11, 11, 11, 11, 11, 11, 11, 11, 10, 9, 9, 9, 9, 9, 8],
  [10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10],
];

const _tame = [
  ['...##.......', '...###......', '...####.....'], // cat
  ['..###.......', '..#o##......', '..#oo#......'], // bear
  ['.....oo.....', '.....oo.....', '......#.....'], // antennae
  ['........ooo.', '.........oo.', '...........#'], // sprout
  ['............', '.......#..#.', '......######'], // tuft
];

const _heads = {
  RiskLevel.safe: _tame,
  null: _tame,
  RiskLevel.warning: [
    ['.....oo.....', '.....oo.....', '......#.....'],
    ['............', '..#..#..#..#', '..#..#..#..#'],
    ['..o.........', '..oo........', '...o##......'],
  ],
  RiskLevel.dangerous: [
    ['..o.........', '..oo........', '...ooo......'], // horns
    ['..#...#...##', '..##..##..##', '..###.######'], // spikes
    ['...o....o...', '...oo...oo..', '...ooo..ooo.'], // crown of horns
  ],
};

const _feet = [
  ['....####....', '...#####....'],
  ['..##..##..##', '..##..##..##'],
  ['.....###....', '....####....'],
];

// 14 cells wide, starting at the sixth column
const _smiles = [
  ['...#......#...', '....######....'],
  ['...########...', '....#tttt#....', '.....####.....'],
  ['...#......#...', '....######....', '......tt......'],
  ['.....#..#.....', '......##......'],
  ['....######....', '....#w##w#....', '.....####.....'],
];

const _mouths = {
  RiskLevel.safe: _smiles,
  null: [
    ['..............', '.....####.....'],
    ['......##......', '......##......'],
    ['.....#..#.....', '......##......'],
  ],
  RiskLevel.warning: [
    ['....##..##....', '...#..##..#...'],
    ['..............', '...########...', '.....w..w.....'],
    ['..........#...', '...#######....'],
  ],
  RiskLevel.dangerous: [
    ['.############.', '.#ww#ww#ww#w#.', '.##w##w##w###.', '..##########..'],
    ['##############', '#www######www#', '##w###ww###w##', '.############.'],
    ['.############.', '.#w#w#ww#w#w#.', '.#w#w#ww#w#w#.', '.############.'],
  ],
};

const Map<RiskLevel?, List<(int, int, int)>> _palettes = {
  RiskLevel.safe: [
    (0xFF14B88A, 0xFF0E9C75, 0xFFFFE14D),
    (0xFF3D7BFF, 0xFF2B63DB, 0xFFFF9AD5),
    (0xFFFFFFFF, 0xFFD9E3F0, 0xFFFF8A3D),
    (0xFFFF8FCB, 0xFFEE6FB4, 0xFFFFFFFF),
  ],
  null: [
    (0xFFFFC53D, 0xFFF0A91A, 0xFFFFFFFF),
    (0xFF6FE0FF, 0xFF45C3E8, 0xFFFFE14D),
    (0xFFFF9AD5, 0xFFF07ABF, 0xFFFFFFFF),
  ],
  RiskLevel.warning: [
    (0xFFFF6A2B, 0xFFE04F12, 0xFFFFF1CC),
    (0xFF9B5CFF, 0xFF7F3FE6, 0xFFFFF1CC),
    (0xFF2F8F83, 0xFF23766B, 0xFFFFF1CC),
  ],
  RiskLevel.dangerous: [
    (0xFF5A1A78, 0xFF451160, 0xFFFFF1CC),
    (0xFF2E2A5C, 0xFF221E47, 0xFFFFF1CC),
    (0xFF8E0F2F, 0xFF730A24, 0xFFFFF1CC),
  ],
};
