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
}
