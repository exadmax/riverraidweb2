import 'package:flutter_test/flutter_test.dart';
import 'package:riverraidweb2/components/pixel_sprites.dart';

void main() {
  group('1942 pixel sprites', () {
    final sprites = <String, List<String>>{
      'player': playerSprite,
      'enemyPlane': enemyPlaneSprite,
      'helicopter': helicopterSprite,
      'ship': shipSprite,
      'fuel': fuelSprite,
      'tree': treeSprite,
      'rock': rockSprite,
    };

    test('every sprite map is rectangular', () {
      for (final entry in sprites.entries) {
        final width = entry.value.first.length;
        for (final row in entry.value) {
          expect(row.length, width, reason: '${entry.key} row "$row"');
        }
      }
    });

    test('every pixel character has a palette color', () {
      final palettes = [planePalette, fuelPalette, naturePalette];
      for (final entry in sprites.entries) {
        final chars = entry.value.join().split('').toSet()..remove('.');
        for (final ch in chars) {
          expect(palettes.any((p) => p.containsKey(ch)), isTrue,
              reason: '${entry.key} uses unmapped pixel "$ch"');
        }
      }
    });
  });
}
