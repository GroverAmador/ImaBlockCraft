import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../core/color_lab.dart';
import '../../core/models.dart';

const minResolution = 1;
const maxResolution = 1024;

class ConversionOptions {
  const ConversionOptions({
    this.mode = MosaicMode.front,
    this.reliefLimit = 0,
    this.saturation = 1,
    this.hue = 0,
  });

  final MosaicMode mode;
  final int reliefLimit;
  final double saturation;
  final double hue;
}

Future<BlockMosaic> convertImage(
  Uint8List bytes,
  int resolution,
  List<MinecraftBlock> palette, {
  ConversionOptions options = const ConversionOptions(),
}) {
  final eligible = options.mode == MosaicMode.map
      ? palette.where((block) => block.mapRgb != null).toList()
      : palette;
  if (resolution < minResolution ||
      resolution > maxResolution ||
      eligible.isEmpty) {
    throw ArgumentError(
      'Se necesita una resolución válida y al menos un bloque',
    );
  }
  if (options.reliefLimit < 0 ||
      !options.hue.isFinite ||
      !options.saturation.isFinite ||
      options.saturation < 0) {
    throw ArgumentError('Ajustes de conversión inválidos');
  }
  return Isolate.run(() => _convert(bytes, resolution, eligible, options));
}

BlockMosaic _convert(
  Uint8List bytes,
  int resolution,
  List<MinecraftBlock> palette,
  ConversionOptions options,
) {
  final decoder = img.findDecoderForData(bytes);
  if (decoder == null ||
      (decoder is! img.PngDecoder && decoder is! img.JpegDecoder)) {
    throw const FormatException('Selecciona una imagen PNG o JPEG válida');
  }
  final decoded = decoder.decode(bytes);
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
  final map = options.mode == MosaicMode.map;
  final relief = map ? options.reliefLimit : 0;
  // Blocks that share a map color also share all their relief tones.
  final mapColors = <int>{};
  final candidates = map
      ? palette.where((block) => mapColors.add(block.mapRgb!)).toList()
      : palette;
  final shades = {
    for (final step in relief == 0 ? [0] : [0, -1, 1])
      step: [
        for (final block in candidates)
          (block, map ? _labOf(mapShade(block.mapRgb!, step)) : block.lab),
      ],
  };
  final matches = <(int, bool, bool), (MinecraftBlock, int)>{};
  final cells = <String>[];
  final styles = <String, BlockStyle>{};
  final elevations = relief == 0 ? null : <int>[];
  for (final pixel in resized) {
    final alpha = resized.hasAlpha ? pixel.aNormalized : 1.0;
    final r = (255 * (1 - alpha + alpha * pixel.rNormalized)).round();
    final g = (255 * (1 - alpha + alpha * pixel.gNormalized)).round();
    final b = (255 * (1 - alpha + alpha * pixel.bNormalized)).round();
    final rgb = _adjustColor(r, g, b, options);
    final north = elevations == null || cells.length < width
        ? 0
        : elevations[cells.length - width];
    final canDescend = north > 0;
    final canAscend = north < relief;
    // Photos can contain hundreds of thousands of distinct RGB values.
    if (matches.length >= 65536) matches.clear();
    final (block, step) = matches.putIfAbsent((rgb, canDescend, canAscend), () {
      final lab = _labOf(rgb);
      var best = palette.first;
      var bestStep = 0;
      var minDistance = double.infinity;
      for (final entry in shades.entries) {
        final step = entry.key;
        if ((step < 0 && !canDescend) || (step > 0 && !canAscend)) {
          continue;
        }
        for (final (candidate, color) in entry.value) {
          final distance = deltaE76Squared(lab, color);
          if (distance < minDistance) {
            best = candidate;
            bestStep = step;
            minDistance = distance;
          }
        }
      }
      return (best, bestStep);
    });
    cells.add(block.minecraftId);
    elevations?.add(north + step);
    styles.putIfAbsent(
      block.minecraftId,
      () => (name: block.name, rgb: map ? block.mapRgb! : block.rgb),
    );
  }
  return BlockMosaic(
    width: width,
    height: height,
    aspectRatio: ratio,
    cells: cells,
    mode: options.mode,
    styles: styles,
    elevations: elevations,
  );
}

Lab _labOf(int rgb) => rgbToLab((rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255);

int _adjustColor(int r, int g, int b, ConversionOptions options) {
  if (options.saturation == 1 && options.hue == 0) {
    return (r << 16) | (g << 8) | b;
  }
  final hsl = img.rgbToHsl(r, g, b);
  final rgb = [0, 0, 0];
  img.hslToRgb(
    (hsl[0] + options.hue / 360) % 1,
    (hsl[1] * options.saturation).clamp(0, 1),
    hsl[2],
    rgb,
  );
  return (rgb[0] << 16) | (rgb[1] << 8) | rgb[2];
}
