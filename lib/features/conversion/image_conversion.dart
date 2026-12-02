import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../core/color_lab.dart';
import '../../core/models.dart';

const resolutions = [16, 32, 64, 96, 128];

Future<BlockMosaic> convertImage(
  Uint8List bytes,
  int resolution,
  List<MinecraftBlock> palette,
) {
  if (!resolutions.contains(resolution) || palette.isEmpty) {
    throw ArgumentError(
      'Se necesita una resolución válida y al menos un bloque',
    );
  }
  return Isolate.run(() => _convert(bytes, resolution, palette));
}

BlockMosaic _convert(
  Uint8List bytes,
  int resolution,
  List<MinecraftBlock> palette,
) {
  final decoder = img.findDecoderForData(bytes);
  if (decoder is! img.PngDecoder && decoder is! img.JpegDecoder) {
    throw const FormatException('Selecciona una imagen PNG o JPEG válida');
  }
  final decoded = decoder!.decode(bytes);
  if (decoded == null) {
    throw const FormatException('No se pudo decodificar la imagen');
  }
  final source = img.bakeOrientation(decoded);
  final ratio = source.width / source.height;
  final width = ratio >= 1
      ? resolution
      : math.max(1, (resolution * ratio).round());
  final height = ratio <= 1
      ? resolution
      : math.max(1, (resolution / ratio).round());
  final resized = img.copyResize(
    source,
    width: width,
    height: height,
    interpolation: img.Interpolation.nearest,
  );
  final matches = <int, String>{};
  final cells = <String>[];
  for (final pixel in resized) {
    final alpha = resized.hasAlpha ? pixel.aNormalized : 1.0;
    final r = (255 * (1 - alpha + alpha * pixel.rNormalized)).round();
    final g = (255 * (1 - alpha + alpha * pixel.gNormalized)).round();
    final b = (255 * (1 - alpha + alpha * pixel.bNormalized)).round();
    final rgb = (r << 16) | (g << 8) | b;
    cells.add(
      matches.putIfAbsent(rgb, () {
        final lab = rgbToLab(r, g, b);
        var best = palette.first;
        var minDistance = deltaE76Squared(lab, best.lab);
        for (final block in palette.skip(1)) {
          final distance = deltaE76Squared(lab, block.lab);
          if (distance < minDistance) {
            best = block;
            minDistance = distance;
          }
        }
        return best.minecraftId;
      }),
    );
  }
  return BlockMosaic(
    width: width,
    height: height,
    aspectRatio: ratio,
    cells: cells,
  );
}
