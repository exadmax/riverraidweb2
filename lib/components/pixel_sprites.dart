import 'package:flutter/material.dart';

/// 1942-style arcade pixel art, drawn from code: every sprite is a map of
/// characters, one character = one chunky pixel, rendered as hard-edged
/// squares (no anti-aliased curves) with a limited arcade palette.
/// Original sprites inspired by the genre, not copied from any game.
class ArcadePalette {
  static const ink = Color(0xFF14141E);
  static const white = Color(0xFFF8F8F8);
  static const yellow = Color(0xFFF8D038);
  static const orange = Color(0xFFF87818);
  static const red = Color(0xFFD82818);
  static const darkRed = Color(0xFF8C1810);
  static const olive = Color(0xFF5C7C28);
  static const oliveLight = Color(0xFF94BC4C);
  static const oliveDark = Color(0xFF385018);
  static const canopy = Color(0xFF58C8F8);
  static const silver = Color(0xFFC8CCD4);
  static const steel = Color(0xFF707888);
  static const steelDark = Color(0xFF404858);
  static const water = Color(0xFF0848A8);
  static const waterDark = Color(0xFF063878);
  static const waterLight = Color(0xFF2890E0);
  static const foam = Color(0xFFB8E8F8);
  static const grass = Color(0xFF2C7C2C);
  static const grassDark = Color(0xFF1C5C20);
  static const grassLight = Color(0xFF4CA83C);
  static const sand = Color(0xFFE0C088);
  static const sandDark = Color(0xFFB89458);
  static const wood = Color(0xFF8C5C30);
  static const woodDark = Color(0xFF5C3A1C);
}

/// Draws [rows] as pixels fitted to [width], centered on [center].
/// [flash] renders the whole sprite white (damage feedback, arcade style).
void drawPixelMap(
  Canvas canvas,
  List<String> rows,
  Map<String, Color> palette, {
  required double width,
  Offset center = Offset.zero,
  bool flash = false,
}) {
  if (rows.isEmpty) return;
  final cols = rows.first.length;
  final px = width / cols;
  final originX = center.dx - width / 2;
  final originY = center.dy - px * rows.length / 2;
  final paint = Paint();
  for (var y = 0; y < rows.length; y++) {
    final row = rows[y];
    for (var x = 0; x < row.length; x++) {
      final ch = row[x];
      if (ch == '.') continue;
      final color = flash ? ArcadePalette.white : palette[ch];
      if (color == null) continue;
      paint.color = color;
      // +0.6 overlap avoids hairline gaps between pixels when scaled.
      canvas.drawRect(
        Rect.fromLTWH(originX + x * px, originY + y * px, px + 0.6, px + 0.6),
        paint,
      );
    }
  }
}

const _planePalette = <String, Color>{
  'K': ArcadePalette.ink,
  'G': ArcadePalette.olive,
  'g': ArcadePalette.oliveLight,
  'd': ArcadePalette.oliveDark,
  'B': ArcadePalette.canopy,
  'W': ArcadePalette.white,
  'R': ArcadePalette.red,
  'Y': ArcadePalette.yellow,
  'S': ArcadePalette.silver,
  's': ArcadePalette.steel,
  'D': ArcadePalette.darkRed,
  'O': ArcadePalette.orange,
};

/// Player: twin-boom prop fighter in the 1942 spirit, nose up.
const playerSprite = <String>[
  '.......KK.......',
  '......KGGK......',
  '......KBBK......',
  '.....KGggGK.....',
  '..KK.KGGGGK.KK..',
  '.KddKKGGGGKKddK.',
  'KGGGGGGGGGGGGGGK',
  'KGWGGKGGGGKGGWGK',
  '.KKK.KGGGGK.KKK.',
  '.....KGKKGK.....',
  '....KGG..GGK....',
  '....KdG..GdK....',
  '...KGGG..GGGK...',
  '...KKKK..KKKK...',
];

/// Enemy fighter, nose down toward the player, red sun roundels.
const enemyPlaneSprite = <String>[
  '...KKK......KKK...',
  '..KsssK....KsssK..',
  '..KsSSK.KK.KsSsK..',
  '...KK.KSSSSK.KK...',
  '.....KSSBBSSK.....',
  'KSSSSSSSSSSSSSSSSK',
  'KSRRSSKSSSSKSSRRsK',
  '.KKKK.KSSSSK.KKKK.',
  '......KSSSSK......',
  '......KsSSsK......',
  '.......KSSK.......',
  '.......KRRK.......',
  '........KK........',
];

/// Helicopter body (rotor is animated separately as pixel blades).
const helicopterSprite = <String>[
  '.......KK.......',
  '......KYYK......',
  '.....KYOOYK.....',
  '....KYOOOOK.....',
  '....KOBBBOK.....',
  '...KOBBBBBOK....',
  '...KOOOOKOOK....',
  '....KOOOOOK.....',
  '.....KOOOK......',
  '......KOK.......',
  '......KOK.......',
  '.....KOOOK......',
  '....KOK.KOK.....',
  '....KK...KK.....',
];

/// Warship on the river, bow down, deck guns and superstructure.
const shipSprite = <String>[
  '.....KKKKKK.....',
  '....KssssssK....',
  '....KsSSSSsK....',
  '...KssKKKKssK...',
  '...KsKWWWWKsK...',
  '..KssKWRRWKssK..',
  '..KsSKWWWWKSsK..',
  '..KssKKKKKKssK..',
  '..KsSSSSSSSSsK..',
  '..KsSKKKKKKSsK..',
  '..KsSKsSSsKSsK..',
  '..KsSKKKKKKSsK..',
  '..KssSSSSSSssK..',
  '...KsSKKKKSsK...',
  '...KssSSSSssK...',
  '....KsSSSSsK....',
  '....KssSSssK....',
  '.....KssssK.....',
  '......KssK......',
  '.......KK.......',
];

/// Fuel depot barge with FUEL lettering in pixels.
const fuelSprite = <String>[
  '.KKKKKKKKKKKKKK.',
  'KOOOOOOOOOOOOOOK',
  'KOKKOKKOKKOKKOKK',
  'KOFKKUKKEKKLKKOK',
  'KOFKKUKKEKKLKKOK',
  'KOFFKUKKEEKKLKKK',
  'KOFKKUKKEKKLKKOK',
  'KOFKKUUKEEKKLLLK',
  'KOKKOKKOKKOKKOKK',
  'KOOOOOOOOOOOOOOK',
  '.KKKKKKKKKKKKKK.',
];

const treeSprite = <String>[
  '...KK...',
  '..KggK..',
  '.KgGGgK.',
  'KGGGGGGK',
  'KGGddGGK',
  '.KGGGGK.',
  '...KK...',
  '...KK...',
];

const rockSprite = <String>[
  '..KKKK..',
  '.KSSSSK.',
  'KSsSSsSK',
  'KssssssK',
  '.KKKKKK.',
];

Map<String, Color> get planePalette => _planePalette;

const fuelPalette = <String, Color>{
  'K': ArcadePalette.ink,
  'O': ArcadePalette.orange,
  'F': ArcadePalette.white,
  'U': ArcadePalette.white,
  'E': ArcadePalette.white,
  'L': ArcadePalette.white,
};

const naturePalette = <String, Color>{
  'K': ArcadePalette.ink,
  'G': ArcadePalette.grass,
  'g': ArcadePalette.grassLight,
  'd': ArcadePalette.grassDark,
  'S': ArcadePalette.silver,
  's': ArcadePalette.steel,
};
