import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ima_block_craft/core/data/app_database.dart';
import 'package:ima_block_craft/core/models.dart';
import 'package:ima_block_craft/ima_block_craft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('saves dark mode and English from the projects settings', (
    tester,
  ) async {
    Widget app() => ProviderScope(
      key: UniqueKey(),
      overrides: [
        projectsProvider.overrideWith((ref) => Stream.value(<Project>[])),
        paletteProvider.overrideWith((ref) async => []),
      ],
      child: const ImaBlockCraft(),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(find.text('Saved projects'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('No saved projects yet'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.byTooltip('Create project'));
    await tester.pumpAndSettle();
    expect(find.text('New project'), findsOneWidget);
    expect(find.text('Import'), findsOneWidget);
  });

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

    await tester.tap(find.byType(BackButton));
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
    final projectCard = find.ancestor(
      of: find.text('Mi mosaico'),
      matching: find.byType(Card),
    );
    expect(projectCard, findsOneWidget);
    final tile = tester.widget<ListTile>(
      find.descendant(of: projectCard, matching: find.byType(ListTile)),
    );
    expect(tile.leading, isNotNull);
    await tester.tap(find.text('Mi mosaico'));
    await tester.pumpAndSettle();
    expect(find.text('Mi mosaico'), findsOneWidget);
    expect(find.text('1 × 1 · 1 bloques'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    expect(find.text('Mapas de 128 × 128'), findsNothing);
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
