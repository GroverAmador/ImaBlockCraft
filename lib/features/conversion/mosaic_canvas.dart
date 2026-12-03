import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';

class MosaicCanvas extends StatefulWidget {
  const MosaicCanvas({super.key, required this.mosaic, this.palette = const {}});

  final BlockMosaic mosaic;
  final Map<String, MinecraftBlock> palette;

  @override
  State<MosaicCanvas> createState() => _MosaicCanvasState();
}

class _MosaicCanvasState extends State<MosaicCanvas> {
  final _transform = TransformationController();
  (int, int)? _selected;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mosaic = widget.mosaic;
    final selected = _selected;
    final id = selected == null ? null : mosaic.blockAt(selected.$1, selected.$2);
    final block = widget.palette[id];
    final rgb = selected == null
        ? null
        : mosaic.colorAt(selected.$1, selected.$2) ?? block?.rgb;
    final color = rgb == null ? null : rgb.toRadixString(16).padLeft(6, '0').toUpperCase();
    return Column(
      children: [
        ListTile(
          leading: rgb == null
              ? const Icon(Icons.grid_on)
              : CircleAvatar(backgroundColor: Color(0xFF000000 | rgb)),
          title: Text(mosaic.styles[id]?.name ?? block?.name ?? id ??
              'Toca un bloque para inspeccionarlo'),
          subtitle: selected == null
              ? null
              : Text([
                  '(${selected.$1}, ${selected.$2})',
                  if (color != null) '#$color',
                  if (mosaic.elevations != null)
                    'Altura ${mosaic.elevationAt(selected.$1, selected.$2)}',
                ].join(' · ')),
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
                  maxScale: 32,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: viewport,
                      painter: _MosaicPainter(
                        mosaic,
                        widget.palette,
                        grid,
                        cell,
                        selected,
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

class _MosaicPainter extends CustomPainter {
  const _MosaicPainter(
    this.mosaic,
    this.palette,
    this.grid,
    this.cell,
    this.selected,
  );

  final BlockMosaic mosaic;
  final Map<String, MinecraftBlock> palette;
  final Rect grid;
  final double cell;
  final (int, int)? selected;

  Rect _cellRect(int x, int y) =>
      Rect.fromLTWH(grid.left + x * cell, grid.top + y * cell, cell, cell);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < mosaic.height; y++) {
      for (var x = 0; x < mosaic.width; x++) {
        final rgb = mosaic.colorAt(x, y) ?? palette[mosaic.blockAt(x, y)]?.rgb;
        paint.color = rgb == null ? Colors.grey : Color(0xFF000000 | rgb);
        canvas.drawRect(_cellRect(x, y), paint);
      }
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
      mosaic != oldDelegate.mosaic ||
      palette != oldDelegate.palette ||
      grid != oldDelegate.grid ||
      selected != oldDelegate.selected;
}
