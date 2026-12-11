import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/models.dart';
import '../../core/widgets/block_thumbnail.dart';
import 'mosaic_raster.dart';

const _mapSide = 128;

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
  bool _showBlocks = false;
  bool _showMaps = false;

  @override
  void initState() {
    super.initState();
    unawaited(_renderMosaic());
  }

  @override
  void didUpdateWidget(MosaicCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mosaic != oldWidget.mosaic ||
        widget.palette != oldWidget.palette) {
      _selected = null;
      _raster?.dispose();
      _raster = null;
      unawaited(_renderMosaic());
    }
  }

  Future<void> _renderMosaic() async {
    final generation = ++_rasterGeneration;
    // Rasterize once at one pixel per block. Panning, zoom and selection
    // can then draw the same image regardless of the number of cells.
    final image = await rasterizeMosaic(widget.mosaic, palette: widget.palette);
    if (!mounted || generation != _rasterGeneration) {
      image.dispose();
      return;
    }
    setState(() => _raster = image);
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
    final isMap = mosaic.mode == MosaicMode.map;
    final mapColumns = (mosaic.width + _mapSide - 1) ~/ _mapSide;
    final mapRows = (mosaic.height + _mapSide - 1) ~/ _mapSide;
    final mapCount = mapColumns * mapRows;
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
            id == null
                ? context.tr(
                    'Toca un bloque para inspeccionarlo',
                    'Tap a block to inspect it',
                  )
                : context.blockName(id, mosaic.styles[id]?.name ?? block?.name),
          ),
          subtitle: selected == null
              ? null
              : Text(
                  [
                    '(${selected.$1}, ${selected.$2})',
                    if (color != null) '#$color',
                    if (mosaic.elevations != null)
                      '${context.tr('Altura relativa', 'Relative height')} ${mosaic.elevationAt(selected.$1, selected.$2)}',
                  ].join(' · '),
                ),
          trailing: IconButton(
            tooltip: context.tr('Restablecer zoom', 'Reset zoom'),
            onPressed: () => _transform.value = Matrix4.identity(),
            icon: const Icon(Icons.center_focus_strong),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          children: [
            _GridSwitch(
              label: context.tr('Cuadrícula', 'Block grid'),
              value: _showBlocks,
              onChanged: (value) => setState(() => _showBlocks = value),
            ),
            if (isMap)
              _GridSwitch(
                label: context.tr('Mapas de 128 × 128', '128 × 128 maps'),
                value: _showMaps,
                onChanged: (value) => setState(() => _showMaps = value),
              ),
          ],
        ),
        if (isMap && _showMaps)
          Text(
            context.tr(
              '$mapCount ${mapCount == 1 ? 'mapa' : 'mapas'} · $mapColumns columnas × $mapRows filas',
              '$mapCount ${mapCount == 1 ? 'map' : 'maps'} · $mapColumns columns × $mapRows rows',
            ),
            textAlign: TextAlign.center,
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
                      painter: _MosaicPainter(
                        raster: _raster,
                        grid: grid,
                        cell: cell,
                        selected: selected,
                        width: mosaic.width,
                        height: mosaic.height,
                        transform: _transform,
                        showBlocks: _showBlocks,
                        showMaps: isMap && _showMaps,
                      ),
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

class _GridSwitch extends StatelessWidget {
  const _GridSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        Switch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

class _MosaicPainter extends CustomPainter {
  _MosaicPainter({
    required this.raster,
    required this.grid,
    required this.cell,
    required this.selected,
    required this.width,
    required this.height,
    required this.transform,
    required this.showBlocks,
    required this.showMaps,
  }) : super(repaint: transform);

  final ui.Image? raster;
  final Rect grid;
  final double cell;
  final (int, int)? selected;
  final int width, height;
  final TransformationController transform;
  final bool showBlocks, showMaps;

  Rect _cellRect(int x, int y) =>
      Rect.fromLTWH(grid.left + x * cell, grid.top + y * cell, cell, cell);

  Path _gridLines(int step) {
    final path = Path()..addRect(grid);
    for (var column = step; column < width; column += step) {
      final x = grid.left + column * cell;
      path
        ..moveTo(x, grid.top)
        ..lineTo(x, grid.bottom);
    }
    for (var row = step; row < height; row += step) {
      final y = grid.top + row * cell;
      path
        ..moveTo(grid.left, y)
        ..lineTo(grid.right, y);
    }
    return path;
  }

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
    final scale = transform.value.getMaxScaleOnAxis();
    if (showBlocks && cell * scale >= 4) {
      canvas.drawPath(
        _gridLines(1),
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 / scale
          ..color = const Color(0x80000000),
      );
    }
    if (showMaps) {
      final lines = _gridLines(_mapSide);
      canvas.drawPath(
        lines,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 / scale
          ..color = Colors.black,
      );
      canvas.drawPath(
        lines,
        paint
          ..strokeWidth = 2 / scale
          ..color = Colors.white,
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
      cell != oldDelegate.cell ||
      width != oldDelegate.width ||
      height != oldDelegate.height ||
      showBlocks != oldDelegate.showBlocks ||
      showMaps != oldDelegate.showMaps ||
      selected != oldDelegate.selected;
}
