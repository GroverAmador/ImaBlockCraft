import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../color_lab.dart';
import '../models.dart';

part 'app_database.g.dart';

class Blocks extends Table {
  TextColumn get minecraftId => text().named('minecraft_id')();
  TextColumn get name => text()();
  IntColumn get r => integer()();
  IntColumn get g => integer()();
  IntColumn get b => integer()();
  TextColumn get hex => text()();
  RealColumn get labL => real().named('lab_l')();
  RealColumn get labA => real().named('lab_a')();
  RealColumn get labB => real().named('lab_b')();

  @override
  Set<Column> get primaryKey => {minecraftId};
}

class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  RealColumn get aspectRatio => real()();
  TextColumn get cellsJson => text()();
  TextColumn get materialsJson => text()();
}

@DriftDatabase(tables: [Blocks, Projects])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'ima_block_craft',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      final seed =
          jsonDecode(await rootBundle.loadString('assets/blocks/palette.json'))
              as List<dynamic>;
      final entries = seed.map((entry) {
        final hex = entry['hex'] as String;
        final rgb = int.parse(hex.substring(1), radix: 16);
        final r = (rgb >> 16) & 255;
        final g = (rgb >> 8) & 255;
        final b = rgb & 255;
        final lab = rgbToLab(r, g, b);
        return BlocksCompanion.insert(
          minecraftId: entry['id'] as String,
          name: entry['name'] as String,
          r: r,
          g: g,
          b: b,
          hex: hex,
          labL: lab.l,
          labA: lab.a,
          labB: lab.b,
        );
      }).toList();
      await transaction(() async {
        await migrator.createAll();
        await batch((batch) => batch.insertAll(blocks, entries));
      });
    },
  );

  Future<List<MinecraftBlock>> loadPalette() async {
    final rows = await (select(
      blocks,
    )..orderBy([(row) => OrderingTerm.asc(row.minecraftId)])).get();
    return [
      for (final row in rows)
        MinecraftBlock(
          minecraftId: row.minecraftId,
          name: row.name,
          r: row.r,
          g: row.g,
          b: row.b,
          hex: row.hex,
          lab: (l: row.labL, a: row.labA, b: row.labB),
        ),
    ];
  }

  Future<List<MinecraftBlock>> loadConversionPalette() async {
    final entries = jsonDecode(
      await rootBundle.loadString('assets/blocks/generated_palette.json'),
    ) as List;
    return entries.map((entry) {
      final hex = entry['hex'] as String;
      final rgb = int.parse(hex.substring(1), radix: 16);
      final r = (rgb >> 16) & 255;
      final g = (rgb >> 8) & 255;
      final b = rgb & 255;
      return MinecraftBlock(
        minecraftId: entry['id'] as String,
        name: entry['name'] as String,
        r: r,
        g: g,
        b: b,
        hex: hex,
        lab: rgbToLab(r, g, b),
        mapRgb: entry['mapRgb'] as int?,
      );
    }).toList();
  }

  Future<int> saveProject(String name, BlockMosaic mosaic) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name');
    final styles = mosaic.styles.isEmpty
        ? await _legacyStyles(mosaic.materials.keys)
        : mosaic.styles;
    final ids = mosaic.materials.keys.toList();
    final indices = {for (var i = 0; i < ids.length; i++) ids[i]: i};
    return into(projects).insert(
      ProjectsCompanion.insert(
        name: trimmed,
        createdAt: DateTime.now().toUtc(),
        width: mosaic.width,
        height: mosaic.height,
        aspectRatio: mosaic.aspectRatio,
        cellsJson: jsonEncode({
          'mode': mosaic.mode.name,
          'blocks': [
            for (final id in ids)
              [id, styles[id]?.name ?? id, styles[id]?.rgb ?? 0x808080],
          ],
          'cells': [for (final id in mosaic.cells) indices[id]],
          if (mosaic.elevations case final elevations?) 'elevations': elevations,
        }),
        materialsJson: jsonEncode(mosaic.materials),
      ),
    );
  }

  Stream<List<Project>> watchProjects() =>
      (select(projects)..orderBy([(row) => OrderingTerm.desc(row.id)])).watch();

  Future<SavedProject?> openProject(int id) async {
    final row = await (select(
      projects,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final payload = jsonDecode(row.cellsJson);
    final List<String> cells;
    final Map<String, BlockStyle> styles;
    var mode = MosaicMode.front;
    List<int>? elevations;
    if (payload is List) {
      cells = List<String>.from(payload);
      styles = await _legacyStyles(cells.toSet());
    } else {
      final blocks = payload['blocks'] as List;
      cells = [
        for (final index in payload['cells'] as List)
          blocks[index as int][0] as String,
      ];
      styles = {
        for (final block in blocks)
          block[0] as String: (name: block[1] as String, rgb: block[2] as int),
      };
      mode = MosaicMode.values.byName(payload['mode'] as String);
      if (payload['elevations'] case final List values) {
        elevations = List<int>.from(values);
      }
    }
    return SavedProject(
      id: row.id,
      name: row.name,
      createdAt: row.createdAt,
      mosaic: BlockMosaic(
        width: row.width,
        height: row.height,
        aspectRatio: row.aspectRatio,
        cells: cells,
        styles: styles,
        mode: mode,
        elevations: elevations,
      ),
    );
  }

  Future<Map<String, BlockStyle>> _legacyStyles(Iterable<String> ids) async {
    final rows = await (select(blocks)
          ..where((row) => row.minecraftId.isIn(ids)))
        .get();
    return {
      for (final row in rows)
        row.minecraftId: (
          name: row.name,
          rgb: (row.r << 16) | (row.g << 8) | row.b,
        ),
    };
  }

  Future<int> deleteProject(int id) =>
      (delete(projects)..where((row) => row.id.equals(id))).go();
}
