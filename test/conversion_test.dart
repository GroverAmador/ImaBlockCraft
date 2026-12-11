import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:ima_block_craft/core/color_lab.dart';
import 'package:ima_block_craft/core/data/app_database.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test('uses the packaged map and front colors without downloading', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final palette = await database.loadConversionPalette();
    final ids = palette.map((block) => block.minecraftId).toSet();
    expect(ids, hasLength(palette.length));
    expect(
      ids,
      containsAll([
        'minecraft:white_wool',
        'minecraft:blue_terracotta',
        'minecraft:oak_planks',
        'minecraft:quartz_block',
        'minecraft:oxidized_cut_copper',
        'minecraft:cyan_glazed_terracotta',
      ]),
    );
    for (final id in ids) {
      final name = id.split(':').last;
      final texture = await rootBundle.load('assets/blocks/textures/$name.png');
      final bytes = texture.buffer.asUint8List(
        texture.offsetInBytes,
        texture.lengthInBytes,
      );
      expect(
        img.decodePng(bytes),
        isNotNull,
        reason: 'Invalid texture for $id',
      );
    }
    final white = palette.singleWhere(
      (block) => block.minecraftId == 'minecraft:white_concrete',
    );
    final pixels = img.Image(width: 1, height: 1)
      ..setPixelRgb(0, 0, white.r, white.g, white.b);
    final bytes = img.encodePng(pixels);
    final front = await convertImage(bytes, 16, palette);
    final map = await convertImage(
      bytes,
      16,
      palette,
      options: const ConversionOptions(mode: MosaicMode.map),
    );

    expect(front.blockAt(0, 0), white.minecraftId);
    expect(front.colorAt(0, 0), 0xCFD5D6);
    expect(map.blockAt(0, 0), white.minecraftId);
    expect(map.colorAt(0, 0), 0xDCDCDC);
    expect(map.elevations, isNull);
  });

  test(
    'supports custom sizes up to 1024 and selects non-concrete colors',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final palette = await database.loadConversionPalette();
      final emerald = palette.singleWhere(
        (block) => block.minecraftId == 'minecraft:emerald_block',
      );
      final mapRgb = mapShade(emerald.mapRgb!, 0);
      final source = img.Image(width: 2, height: 1)
        ..setPixelRgb(
          0,
          0,
          (mapRgb >> 16) & 255,
          (mapRgb >> 8) & 255,
          mapRgb & 255,
        )
        ..setPixelRgb(1, 0, 220, 220, 220);
      final bytes = img.encodePng(source);
      const map = ConversionOptions(mode: MosaicMode.map);
      final custom = await convertImage(bytes, 333, palette, options: map);
      expect((custom.width, custom.height), (333, 167));
      final large = await convertImage(bytes, 1024, palette, options: map);
      expect((large.width, large.height), (1024, 512));
      expect(large.blockAt(0, 0), emerald.minecraftId);
      expect(large.colorAt(0, 0), mapRgb);
      expect(large.materials[emerald.minecraftId], 512 * 512);
      expect(() => convertImage(bytes, 1025, palette), throwsArgumentError);
    },
  );

  test('applies JPEG EXIF orientation before sizing and sampling', () async {
    final source = img.Image(width: 400, height: 200)
      ..exif.imageIfd.orientation = 6;
    img.fillRect(
      source,
      x1: 200,
      y1: 0,
      x2: 399,
      y2: 199,
      color: img.ColorRgb8(255, 255, 255),
    );
    final palette = [gray('black', 0), gray('white', 255)];
    final portrait = await convertImage(img.encodeJpg(source), 64, palette);
    final landscape = await convertImage(img.encodePng(source), 64, palette);
    final narrow = await convertImage(
      img.encodePng(img.Image(width: 1, height: 400)),
      64,
      palette,
    );
    expect((portrait.width, portrait.height), (32, 64));
    expect(portrait.blockAt(0, 0), 'black');
    expect(portrait.blockAt(0, 63), 'white');
    expect((landscape.width, landscape.height), (64, 32));
    expect((narrow.width, narrow.height), (1, 64));
    await expectLater(
      convertImage(img.encodeGif(source), 64, palette),
      throwsFormatException,
    );
  });

  test('hue and saturation affect the selected block', () async {
    final pixels = img.Image(width: 1, height: 1)..setPixelRgb(0, 0, 255, 0, 0);
    final bytes = img.encodePng(pixels);
    final palette = [
      for (final (name, r, g, b) in [
        ('red', 255, 0, 0),
        ('green', 0, 255, 0),
        ('gray', 128, 128, 128),
      ])
        MinecraftBlock(
          minecraftId: name,
          name: name,
          r: r,
          g: g,
          b: b,
          hex:
              '#${((r << 16) | (g << 8) | b).toRadixString(16).padLeft(6, '0')}',
          lab: rgbToLab(r, g, b),
        ),
    ];
    for (final (options, expected) in [
      (const ConversionOptions(), 'red'),
      (const ConversionOptions(hue: 120), 'green'),
      (const ConversionOptions(saturation: 0), 'gray'),
    ]) {
      final mosaic = await convertImage(bytes, 16, palette, options: options);
      expect(mosaic.materials, {expected: 256});
    }
  });

  test(
    'relief follows the north cell and respects both height bounds',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final palette = await database.loadConversionPalette();
      final white = palette.singleWhere(
        (block) => block.minecraftId == 'minecraft:white_concrete',
      );
      final source = img.Image(width: 1, height: 16);
      const levels = [255, 255, 180, 180, 220];
      for (var y = 0; y < levels.length; y++) {
        final level = levels[y];
        source.setPixelRgb(0, y, level, level, level);
      }
      final mosaic = await convertImage(
        img.encodePng(source),
        16,
        [white],
        options: const ConversionOptions(mode: MosaicMode.map, reliefLimit: 1),
      );
      expect(mosaic.elevations!.take(5), [1, 1, 0, 0, 0]);
      expect(mosaic.elevations, everyElement(inInclusiveRange(0, 1)));
      expect(
        [for (var y = 0; y < 5; y++) mosaic.colorAt(0, y)],
        [0xFFFFFF, 0xDCDCDC, 0xB4B4B4, 0xDCDCDC, 0xDCDCDC],
      );
    },
  );
}
