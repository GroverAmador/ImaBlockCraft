import 'color_lab.dart';

enum MosaicMode { map, front }

typedef BlockStyle = ({String name, int rgb});

int mapShade(int rgb, int step) {
  final brightness = switch (step.sign) {
    -1 => 180,
    0 => 220,
    _ => 255,
  };
  int shade(int shift) => ((rgb >> shift) & 255) * brightness ~/ 255;
  return (shade(16) << 16) | (shade(8) << 8) | shade(0);
}

class MinecraftBlock {
  const MinecraftBlock({
    required this.minecraftId,
    required this.name,
    required this.r,
    required this.g,
    required this.b,
    required this.hex,
    required this.lab,
    this.mapRgb,
  });

  final String minecraftId;
  final String name;
  final int r, g, b;
  final String hex;
  final Lab lab;
  final int? mapRgb;
  int get rgb => (r << 16) | (g << 8) | b;
}

class BlockMosaic {
  BlockMosaic({
    required this.width,
    required this.height,
    required this.aspectRatio,
    required List<String> cells,
    this.mode = MosaicMode.front,
    Map<String, BlockStyle> styles = const {},
    List<int>? elevations,
  }) : cells = List.unmodifiable(cells),
       styles = Map.unmodifiable(styles),
       elevations = elevations == null ? null : List.unmodifiable(elevations) {
    if (width <= 0 ||
        height <= 0 ||
        cells.length != width * height ||
        !aspectRatio.isFinite ||
        aspectRatio <= 0 ||
        (elevations != null &&
            (mode != MosaicMode.map || elevations.length != cells.length))) {
      throw ArgumentError('Dimensiones del mosaico inválidas');
    }
    final counts = <String, int>{};
    for (final id in this.cells) {
      counts.update(id, (count) => count + 1, ifAbsent: () => 1);
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final countOrder = b.value.compareTo(a.value);
        return countOrder == 0 ? a.key.compareTo(b.key) : countOrder;
      });
    materials = Map.unmodifiable(Map.fromEntries(sorted));
  }

  final int width, height;
  final double aspectRatio;
  final List<String> cells;
  final MosaicMode mode;
  final Map<String, BlockStyle> styles;
  final List<int>? elevations;
  late final Map<String, int> materials;

  int get total => cells.length;
  String blockAt(int x, int y) => cells[y * width + x];
  int elevationAt(int x, int y) => elevations?[y * width + x] ?? 0;

  int? colorAt(int x, int y) {
    final rgb = styles[blockAt(x, y)]?.rgb;
    if (rgb == null || mode == MosaicMode.front) return rgb;
    final north = y == 0 ? 0 : elevationAt(x, y - 1);
    return mapShade(rgb, elevationAt(x, y) - north);
  }
}

class SavedProject {
  const SavedProject({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.mosaic,
  });

  final int id;
  final String name;
  final DateTime createdAt;
  final BlockMosaic mosaic;
}
