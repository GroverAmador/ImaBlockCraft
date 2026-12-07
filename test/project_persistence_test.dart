import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ima_block_craft/core/data/app_database.dart';
import 'package:ima_block_craft/core/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('seeds the complete catalog in a new SQLite file', () async {
    final directory = await Directory.systemTemp.createTemp('imablockcraft_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/catalog.sqlite');
    final seed =
        jsonDecode(await rootBundle.loadString('assets/blocks/palette.json'))
            as List<dynamic>;
    final expected = {
      for (final entry in seed)
        entry['id'] as String: (
          entry['name'] as String,
          entry['hex'] as String,
        ),
    };
    expect(expected, hasLength(16));

    final database = AppDatabase(NativeDatabase(file));
    try {
      final palette = await database.loadPalette();
      expect({
        for (final block in palette) block.minecraftId: (block.name, block.hex),
      }, expected);
    } finally {
      await database.close();
    }

    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final palette = await reopened.loadPalette();
    expect({
      for (final block in palette) block.minecraftId: (block.name, block.hex),
    }, expected);
  });

  test(
    'seeds the palette and saves, restores, and deletes a project',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final palette = await database.loadPalette();
      expect(palette, hasLength(16));

      final mosaic = BlockMosaic(
        width: 2,
        height: 1,
        aspectRatio: 2,
        cells: [palette.first.minecraftId, palette.last.minecraftId],
      );
      final id = await database.saveProject(' Prueba ', mosaic);
      final rows = await database.watchProjects().first;
      expect(rows.single.name, 'Prueba');
      expect(rows.single.materialsJson, contains(palette.first.minecraftId));

      final restored = (await database.openProject(id))!;
      expect((restored.mosaic.width, restored.mosaic.height), (2, 1));
      expect(restored.mosaic.aspectRatio, 2);
      expect(restored.mosaic.cells, mosaic.cells);
      expect(restored.mosaic.materials, mosaic.materials);

      expect(await database.deleteProject(id), 1);
      expect(await database.openProject(id), isNull);
    },
  );
  test('opens a project stored in the legacy format', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final block = (await database.loadPalette()).first;
    final id = await database
        .into(database.projects)
        .insert(
          ProjectsCompanion.insert(
            name: 'Proyecto anterior',
            createdAt: DateTime.utc(2026, 12, 3),
            width: 2,
            height: 1,
            aspectRatio: 2,
            cellsJson: jsonEncode([block.minecraftId, block.minecraftId]),
            materialsJson: jsonEncode({block.minecraftId: 2}),
          ),
        );

    final mosaic = (await database.openProject(id))!.mosaic;
    expect(mosaic.mode, MosaicMode.front);
    expect(mosaic.cells, [block.minecraftId, block.minecraftId]);
    expect(mosaic.materials, {block.minecraftId: 2});
    expect(mosaic.styles[block.minecraftId]?.name, block.name);
    expect(mosaic.colorAt(0, 0), (block.r << 16) | (block.g << 8) | block.b);
    expect(mosaic.elevations, isNull);
  });

  test('restores a relief map from disk with local block styles', () async {
    final directory = await Directory.systemTemp.createTemp('imablockcraft_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/projects.sqlite');
    final database = AppDatabase(NativeDatabase(file));
    const blockId = 'minecraft:gold_block';
    final mosaic = BlockMosaic(
      width: 1,
      height: 3,
      aspectRatio: 1 / 3,
      cells: const [blockId, blockId, blockId],
      styles: const {blockId: (name: 'Bloque de oro', rgb: 0xDAB122)},
      mode: MosaicMode.map,
      elevations: const [1, 1, 0],
    );
    final int id;
    try {
      id = await database.saveProject('Relieve', mosaic);
    } finally {
      await database.close();
    }

    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    expect((await reopened.watchProjects().first).single.id, id);
    final restored = (await reopened.openProject(id))!.mosaic;
    expect((restored.width, restored.height), (1, 3));
    expect(restored.aspectRatio, mosaic.aspectRatio);
    expect(restored.mode, MosaicMode.map);
    expect(restored.styles, mosaic.styles);
    expect(restored.cells, mosaic.cells);
    expect(restored.materials, mosaic.materials);
    expect(restored.elevations, [1, 1, 0]);
    expect(
      [for (var y = 0; y < 3; y++) restored.colorAt(0, y)],
      [for (var y = 0; y < 3; y++) mosaic.colorAt(0, y)],
    );

    expect(await reopened.deleteProject(id), 1);
    expect(await reopened.watchProjects().first, isEmpty);
  });
}
