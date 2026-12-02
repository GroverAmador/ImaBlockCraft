import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';

class MosaicCanvas extends StatefulWidget {
  const MosaicCanvas({super.key, required this.mosaic, required this.palette});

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
    final block = selected == null
        ? null
        : widget.palette[mosaic.blockAt(selected.$1, selected.$2)];
    return Column(
      children: [
        ListTile(
          leading: block == null
              ? const Icon(Icons.grid_on)
              : CircleAvatar(backgroundColor: _color(block)),
          title: Text(block?.name ?? 'Toca un bloque para inspeccionarlo'),
          subtitle: selected == null
              ? null
              : Text('(${selected.$1}, ${selected.$2}) · ${block?.hex ?? ''}'),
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

Color _color(MinecraftBlock block) =>
    Color.fromARGB(255, block.r, block.g, block.b);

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
        final block = palette[mosaic.blockAt(x, y)];
        paint.color = block == null ? Colors.grey : _color(block);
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
