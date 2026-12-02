import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:ima_block_craft/core/color_lab.dart';
import 'package:ima_block_craft/core/models.dart';
import 'package:ima_block_craft/features/conversion/image_conversion.dart';

MinecraftBlock gray(String id, int level) => MinecraftBlock(
  minecraftId: id,
  name: id,
  r: level,
  g: level,
  b: level,
  hex: level == 0 ? '#000000' : '#FFFFFF',
  lab: rgbToLab(level, level, level),
);

void main() {
  test('CIELAB maps reference black and white to the expected lightness', () {
    final black = rgbToLab(0, 0, 0);
    final white = rgbToLab(255, 255, 255);
    expect(black.l, closeTo(0, 0.0001));
    expect(white.l, closeTo(100, 0.0001));
    expect(deltaE76(black, white), closeTo(100, 0.0001));
  });

  test(
    'nearest-neighbor preserves proportions and counts opaque and transparent pixels',
    () async {
      final source = img.Image(width: 2, height: 1, numChannels: 4)
        ..setPixelRgba(0, 0, 0, 0, 0, 255)
        ..setPixelRgba(1, 0, 0, 0, 0, 0);
      final mosaic = await convertImage(img.encodePng(source), 16, [
        gray('black', 0),
        gray('white', 255),
      ]);
      expect((mosaic.width, mosaic.height), (16, 8));
      expect(mosaic.aspectRatio, 2);
      expect(mosaic.blockAt(0, 0), 'black');
      expect(mosaic.blockAt(15, 7), 'white');
      expect(mosaic.materials, {'black': 64, 'white': 64});
      expect(mosaic.total, 128);
    },
  );
}
