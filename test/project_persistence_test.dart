import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ima_block_craft/core/data/app_database.dart';
import 'package:ima_block_craft/core/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
