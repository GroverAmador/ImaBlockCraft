import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../core/widgets/block_thumbnail.dart';

class MosaicCanvas extends StatefulWidget {
  const MosaicCanvas({
    super.key,
    required this.mosaic,
    this.palette = const {},
  });

  final BlockMosaic mosaic;
  final Map<String, MinecraftBlock> palette;

  @override
  State<MosaicCanvas> createState() => _MosaicCanvasState();
}

class _MosaicCanvasState extends State<MosaicCanvas> {
  final _transform = TransformationController();
  (int, int)? _selected;
  ui.Image? _raster;
  int _rasterGeneration = 0;

  @override
  void initState() {
    super.initState();
    _renderMosaic();
  }

  @override
  void didUpdateWidget(MosaicCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mosaic != oldWidget.mosaic ||
        widget.palette != oldWidget.palette) {
      _selected = null;
      _raster?.dispose();
      _raster = null;
      _renderMosaic();
    }
  }

  void _renderMosaic() {
    final generation = ++_rasterGeneration;
    final mosaic = widget.mosaic;
    // Rasterize once at one pixel per block. Panning, zoom and selection
    // can then draw the same image regardless of the number of cells.
    final pixels = Uint8List(mosaic.total * 4);
    var offset = 0;
    for (var y = 0; y < mosaic.height; y++) {
      for (var x = 0; x < mosaic.width; x++) {
        final rgb =
            mosaic.colorAt(x, y) ??
            widget.palette[mosaic.blockAt(x, y)]?.rgb ??
            0x9E9E9E;
        pixels[offset++] = (rgb >> 16) & 255;
        pixels[offset++] = (rgb >> 8) & 255;
        pixels[offset++] = rgb & 255;
        pixels[offset++] = 255;
      }
    }
    ui.decodeImageFromPixels(
      pixels,
      mosaic.width,
      mosaic.height,
      ui.PixelFormat.rgba8888,
      (image) {
        if (!mounted || generation != _rasterGeneration) {
          image.dispose();
          return;
        }
        setState(() => _raster = image);
      },
    );
  }

  @override
  void dispose() {
    _raster?.dispose();
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mosaic = widget.mosaic;
    final selected = _selected;
    final id = selected == null
        ? null
        : mosaic.blockAt(selected.$1, selected.$2);
    final block = widget.palette[id];
    final rgb = selected == null
        ? null
        : mosaic.colorAt(selected.$1, selected.$2) ?? block?.rgb;
    final color = rgb == null
        ? null
        : rgb.toRadixString(16).padLeft(6, '0').toUpperCase();
    return Column(
      children: [
        ListTile(
          leading: id == null
              ? const Icon(Icons.grid_on)
              : BlockThumbnail(id: id, rgb: rgb),
          title: Text(
            mosaic.styles[id]?.name ??
                block?.name ??
                id ??
                'Toca un bloque para inspeccionarlo',
          ),
          subtitle: selected == null
              ? null
              : Text(
                  [
                    '(${selected.$1}, ${selected.$2})',
                    if (color != null) '#$color',
                    if (mosaic.elevations != null)
                      'Altura relativa ${mosaic.elevationAt(selected.$1, selected.$2)}',
                  ].join(' · '),
                ),
          trailing: IconButton(
            tooltip: 'Restablecer zoom',
            onPressed: () => _transform.value = Matrix4.identity(),
            icon: const Icon(Icons.center_focus_strong),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewport = constraints.biggest;
              if (viewport.isEmpty) return const SizedBox.shrink();
              final surfaceWidth = math.min(
                viewport.width,
                viewport.height * mosaic.aspectRatio,
              );
              final surfaceHeight = surfaceWidth / mosaic.aspectRatio;
              final cell = math.min(
                surfaceWidth / mosaic.width,
                surfaceHeight / mosaic.height,
              );
              final grid = Rect.fromCenter(
                center: viewport.center(Offset.zero),
                width: cell * mosaic.width,
                height: cell * mosaic.height,
              );
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final point = _transform.toScene(details.localPosition);
                  if (!grid.contains(point)) return;
                  final x = ((point.dx - grid.left) / cell).floor();
                  final y = ((point.dy - grid.top) / cell).floor();
                  if (x >= mosaic.width || y >= mosaic.height) return;
                  setState(() => _selected = (x, y));
                },
                child: InteractiveViewer(
                  alignment: Alignment.topLeft,
                  transformationController: _transform,
                  maxScale: math.max(32.0, 24 / cell),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: viewport,
                      painter: _MosaicPainter(_raster, grid, cell, selected),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MosaicPainter extends CustomPainter {
  const _MosaicPainter(this.raster, this.grid, this.cell, this.selected);

  final ui.Image? raster;
  final Rect grid;
  final double cell;
  final (int, int)? selected;

  Rect _cellRect(int x, int y) =>
      Rect.fromLTWH(grid.left + x * cell, grid.top + y * cell, cell, cell);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    if (raster case final image?) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        grid,
        paint..filterQuality = FilterQuality.none,
      );
    }
    final position = selected;
    if (position != null) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.15
        ..color = Colors.black;
      final rect = _cellRect(position.$1, position.$2);
      canvas.drawRect(rect.deflate(cell * 0.08), paint);
      paint.color = Colors.white;
      canvas.drawRect(rect.deflate(cell * 0.23), paint);
    }
  }

  @override
  bool shouldRepaint(_MosaicPainter oldDelegate) =>
      raster != oldDelegate.raster ||
      grid != oldDelegate.grid ||
      selected != oldDelegate.selected;
}
