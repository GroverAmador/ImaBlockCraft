import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../core/models.dart';

Future<ui.Image> rasterizeMosaic(
  BlockMosaic mosaic, {
  Map<String, MinecraftBlock> palette = const {},
  int? maxSide,
}) {
  final longest = math.max(mosaic.width, mosaic.height);
  final scale = maxSide == null ? 1.0 : math.min(1.0, maxSide / longest);
  final width = math.max(1, (mosaic.width * scale).round());
  final height = math.max(1, (mosaic.height * scale).round());
  final pixels = Uint8List(width * height * 4);
  var offset = 0;
  for (var y = 0; y < height; y++) {
    final row = (2 * y + 1) * mosaic.height ~/ (2 * height);
    for (var x = 0; x < width; x++) {
      final column = (2 * x + 1) * mosaic.width ~/ (2 * width);
      final rgb =
          mosaic.colorAt(column, row) ??
          palette[mosaic.blockAt(column, row)]?.rgb ??
          0x9E9E9E;
      pixels[offset++] = (rgb >> 16) & 255;
      pixels[offset++] = (rgb >> 8) & 255;
      pixels[offset++] = rgb & 255;
      pixels[offset++] = 255;
    }
  }
  final image = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels,
    width,
    height,
    ui.PixelFormat.rgba8888,
    image.complete,
  );
  return image.future;
}
