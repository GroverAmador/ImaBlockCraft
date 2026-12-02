import 'package:flutter_test/flutter_test.dart';
import 'package:ima_block_craft/core/color_lab.dart';
import 'package:ima_block_craft/core/models.dart';
import 'package:ima_block_craft/features/conversion/mosaic_canvas.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('inspects the cell under a tap after zoom and pan', (
    tester,
  ) async {
    final mosaic = BlockMosaic(
      width: 2,
      height: 1,
      aspectRatio: 2,
      cells: ['black', 'white'],
    );
    final white = MinecraftBlock(
      minecraftId: 'white',
      name: 'Concreto blanco',
      r: 255,
      g: 255,
      b: 255,
      hex: '#FFFFFF',
      lab: rgbToLab(255, 255, 255),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MosaicCanvas(mosaic: mosaic, palette: {'white': white}),
        ),
      ),
    );
    final finder = find.byType(InteractiveViewer);
    final viewer = tester.widget<InteractiveViewer>(finder);
    final viewport = tester.getRect(finder);
    final scenePoint = Offset(viewport.width * 0.75, viewport.height * 0.5);
    final target = Offset(viewport.width * 0.5, viewport.height * 0.5);
    final translation = target - scenePoint * 2;
    viewer.transformationController!.value = Matrix4.identity()
      ..setEntry(0, 0, 2)
      ..setEntry(1, 1, 2)
      ..setEntry(0, 3, translation.dx)
      ..setEntry(1, 3, translation.dy);
    await tester.pump();

    await tester.tapAt(viewport.topLeft + target);
    await tester.pump();
    expect(find.text('Concreto blanco'), findsOneWidget);
    expect(find.text('(1, 0) · #FFFFFF'), findsOneWidget);
  });
}
