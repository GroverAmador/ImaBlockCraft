import 'color_lab.dart';

class MinecraftBlock {
  const MinecraftBlock({
    required this.minecraftId,
    required this.name,
    required this.r,
    required this.g,
    required this.b,
    required this.hex,
    required this.lab,
  });

  final String minecraftId;
  final String name;
  final int r, g, b;
  final String hex;
  final Lab lab;
}

class BlockMosaic {
  BlockMosaic({
    required this.width,
    required this.height,
    required this.aspectRatio,
    required List<String> cells,
  }) : cells = List.unmodifiable(cells) {
    if (width <= 0 ||
        height <= 0 ||
        cells.length != width * height ||
        !aspectRatio.isFinite ||
        aspectRatio <= 0) {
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
  late final Map<String, int> materials;

  int get total => cells.length;
  String blockAt(int x, int y) => cells[y * width + x];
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
