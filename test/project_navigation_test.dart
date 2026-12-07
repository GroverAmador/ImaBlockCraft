import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ima_block_craft/core/data/app_database.dart';
import 'package:ima_block_craft/core/models.dart';
import 'package:ima_block_craft/ima_block_craft.dart';
import 'package:material_ui/material_ui.dart';

class _ProjectDatabase extends AppDatabase {
  _ProjectDatabase() : super(NativeDatabase.memory());

  @override
  Future<SavedProject?> openProject(int id) async => SavedProject(
    id: id,
    name: 'Mi mosaico',
    createdAt: DateTime.utc(2026),
    mosaic: BlockMosaic(
      width: 1,
      height: 1,
      aspectRatio: 1,
      cells: ['minecraft:white_concrete'],
      styles: const {
        'minecraft:white_concrete': (name: 'Concreto blanco', rgb: 0xCFD5D6),
      },
    ),
  );
}

void main() {
  testWidgets('opens the empty projects menu and starts a new project with +', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          projectsProvider.overrideWith((ref) => Stream.value(<Project>[])),
          paletteProvider.overrideWith((ref) async => []),
        ],
        child: const ImaBlockCraft(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Proyectos guardados'), findsOneWidget);
    expect(find.text('Aún no hay proyectos guardados'), findsOneWidget);

    await tester.tap(find.byTooltip('Crear proyecto'));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo proyecto'), findsOneWidget);
    expect(find.text('Importar'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Proyectos guardados'), findsOneWidget);
  });

  testWidgets('opens a saved project from the projects menu', (tester) async {
    final database = _ProjectDatabase();
    addTearDown(database.close);
    final project = Project(
      id: 1,
      name: 'Mi mosaico',
      createdAt: DateTime.utc(2026),
      width: 1,
      height: 1,
      aspectRatio: 1,
      cellsJson: '[]',
      materialsJson: '{}',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          projectsProvider.overrideWith((ref) => Stream.value([project])),
          paletteProvider.overrideWith((ref) async => []),
        ],
        child: const ImaBlockCraft(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mi mosaico'));
    await tester.pumpAndSettle();
    expect(find.text('Mi mosaico'), findsOneWidget);
    expect(find.text('1 × 1 · 1 bloques'), findsOneWidget);
    await tester.tap(find.text('Materiales'));
    await tester.pumpAndSettle();
    final card = find.byType(Card);
    expect(card, findsOneWidget);
    expect(find.text('Concreto blanco'), findsOneWidget);
    expect(find.text('minecraft:white_concrete'), findsOneWidget);
    expect(find.text('1 bloque · 100.0 %'), findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: card, matching: find.byType(Image)),
    );
    expect(
      (image.image as AssetImage).assetName,
      'assets/blocks/textures/white_concrete.png',
    );
  });
}
