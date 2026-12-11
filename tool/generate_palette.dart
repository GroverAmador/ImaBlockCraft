import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:ima_block_craft/core/models.dart';

const _version = '1.21.1';
const _github = 'https://raw.githubusercontent.com';
const _data =
    '$_github/PrismarineJS/minecraft-data/'
    'd56346a4e32defcd28d9ba6750957c12001e78d6/data/pc/$_version';
const _textures =
    '$_github/PrismarineJS/minecraft-assets/'
    'e901c88d0dd515e8caf3f59457440ecc3818a417/data/$_version/blocks';
const _mapColors =
    '$_github/rebane2001/mapartcraft/'
    '0f24df5d7a913f978bdd4738de95bc11461d497e/'
    'src/components/mapart/json/coloursJSON.json';

// Additional solid cubes with a fixed texture on the visible face.
const _solidBlocks = {
  'stone': 'Piedra',
  'cobblestone': 'Roca',
  'mossy_cobblestone': 'Roca musgosa',
  'stone_bricks': 'Ladrillos de piedra',
  'mossy_stone_bricks': 'Ladrillos de piedra musgosos',
  'smooth_stone': 'Piedra lisa',
  'granite': 'Granito',
  'polished_granite': 'Granito pulido',
  'diorite': 'Diorita',
  'polished_diorite': 'Diorita pulida',
  'andesite': 'Andesita',
  'polished_andesite': 'Andesita pulida',
  'cobbled_deepslate': 'Pizarra profunda rocosa',
  'deepslate_bricks': 'Ladrillos de pizarra profunda',
  'tuff': 'Toba',
  'calcite': 'Calcita',
  'dripstone_block': 'Bloque de espeleotema',
  'bricks': 'Ladrillos',
  'mud_bricks': 'Ladrillos de barro',
  'mud': 'Barro',
  'dirt': 'Tierra',
  'clay': 'Arcilla',
  'moss_block': 'Bloque de musgo',
  'terracotta': 'Terracota',
  'oak_planks': 'Tablones de roble',
  'spruce_planks': 'Tablones de abeto',
  'birch_planks': 'Tablones de abedul',
  'jungle_planks': 'Tablones de jungla',
  'acacia_planks': 'Tablones de acacia',
  'dark_oak_planks': 'Tablones de roble oscuro',
  'mangrove_planks': 'Tablones de mangle',
  'cherry_planks': 'Tablones de cerezo',
  'bamboo_planks': 'Tablones de bambú',
  'crimson_planks': 'Tablones carmesí',
  'warped_planks': 'Tablones distorsionados',
  'netherrack': 'Netherrack',
  'nether_bricks': 'Ladrillos del Nether',
  'red_nether_bricks': 'Ladrillos rojos del Nether',
  'nether_wart_block': 'Bloque de verrugas del Nether',
  'warped_wart_block': 'Bloque de verrugas distorsionadas',
  'blackstone': 'Piedra negra',
  'obsidian': 'Obsidiana',
  'crying_obsidian': 'Obsidiana llorosa',
  'end_stone': 'Piedra del End',
  'purpur_block': 'Bloque de purpur',
  'prismarine': 'Prismarina',
  'prismarine_bricks': 'Ladrillos de prismarina',
  'dark_prismarine': 'Prismarina oscura',
  'packed_ice': 'Hielo compacto',
  'blue_ice': 'Hielo azul',
  'snow_block': 'Bloque de nieve',
  'coal_block': 'Bloque de carbón',
  'iron_block': 'Bloque de hierro',
  'gold_block': 'Bloque de oro',
  'diamond_block': 'Bloque de diamante',
  'emerald_block': 'Bloque de esmeralda',
  'amethyst_block': 'Bloque de amatista',
  'lapis_block': 'Bloque de lapislázuli',
  'redstone_block': 'Bloque de redstone',
  'copper_block': 'Bloque de cobre',
  'oxidized_copper': 'Cobre oxidado',
  'quartz_block': 'Bloque de cuarzo',
  'quartz_bricks': 'Ladrillos de cuarzo',
  'quartz_pillar': 'Pilar de cuarzo',
  'bone_block': 'Bloque de hueso',
  'sandstone': 'Arenisca',
  'cut_sandstone': 'Arenisca cortada',
  'red_sandstone': 'Arenisca roja',
  'cut_red_sandstone': 'Arenisca roja cortada',
  'end_stone_bricks': 'Ladrillos de piedra del End',
  'purpur_pillar': 'Pilar de purpur',
  'polished_blackstone': 'Piedra negra pulida',
  'polished_blackstone_bricks': 'Ladrillos de piedra negra pulida',
  'gilded_blackstone': 'Piedra negra dorada',
  'polished_deepslate': 'Pizarra profunda pulida',
  'deepslate_tiles': 'Baldosas de pizarra profunda',
  'polished_tuff': 'Toba pulida',
  'tuff_bricks': 'Ladrillos de toba',
  'chiseled_tuff': 'Toba cincelada',
  'chiseled_tuff_bricks': 'Ladrillos de toba cincelados',
  'chiseled_stone_bricks': 'Ladrillos de piedra cincelados',
  'cracked_stone_bricks': 'Ladrillos de piedra agrietados',
  'bamboo_mosaic': 'Mosaico de bambú',
  'stripped_oak_log': 'Tronco de roble sin corteza',
  'stripped_spruce_log': 'Tronco de abeto sin corteza',
  'stripped_birch_log': 'Tronco de abedul sin corteza',
  'stripped_cherry_log': 'Tronco de cerezo sin corteza',
  'stripped_crimson_stem': 'Tallo carmesí sin corteza',
  'stripped_warped_stem': 'Tallo distorsionado sin corteza',
  'sponge': 'Esponja',
  'wet_sponge': 'Esponja mojada',
  'hay_block': 'Bala de heno',
  'dried_kelp_block': 'Bloque de algas secas',
  'honeycomb_block': 'Bloque de panal',
  'glowstone': 'Piedra luminosa',
  'ochre_froglight': 'Luz de rana ocre',
  'verdant_froglight': 'Luz de rana verde',
  'pearlescent_froglight': 'Luz de rana nacarada',
  'exposed_copper': 'Cobre expuesto',
  'weathered_copper': 'Cobre erosionado',
  'cut_copper': 'Cobre cortado',
  'exposed_cut_copper': 'Cobre cortado expuesto',
  'weathered_cut_copper': 'Cobre cortado erosionado',
  'oxidized_cut_copper': 'Cobre cortado oxidado',
  'raw_iron_block': 'Bloque de hierro en bruto',
  'raw_gold_block': 'Bloque de oro en bruto',
  'raw_copper_block': 'Bloque de cobre en bruto',
};

const _frontTextures = {
  'snow_block': 'snow',
  'quartz_block': 'quartz_block_side',
  'bone_block': 'bone_block_side',
  'hay_block': 'hay_block_side',
  'dried_kelp_block': 'dried_kelp_side',
  'ochre_froglight': 'ochre_froglight_side',
  'verdant_froglight': 'verdant_froglight_side',
  'pearlescent_froglight': 'pearlescent_froglight_side',
};

Future<void> main() async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 20)
    ..maxConnectionsPerHost = 8;
  try {
    final concrete =
        jsonDecode(await File('assets/blocks/palette.json').readAsString())
            as List;
    final catalog = <String, String>{
      for (final entry in concrete)
        (entry['id'] as String).split(':').last: entry['name'] as String,
      for (final entry in concrete) ...{
        (entry['id'] as String)
                .split(':')
                .last
                .replaceFirst('_concrete', '_wool'):
            'Lana ${_feminineColor(entry['name'] as String)}',
        (entry['id'] as String)
                .split(':')
                .last
                .replaceFirst('_concrete', '_terracotta'):
            'Terracota ${_feminineColor(entry['name'] as String)}',
      },
      ..._solidBlocks,
      for (final entry in concrete)
        (entry['id'] as String)
                .split(':')
                .last
                .replaceFirst('_concrete', '_glazed_terracotta'):
            'Terracota esmaltada ${_feminineColor(entry['name'] as String)}',
    };
    final blocks = {
      for (final block
          in jsonDecode(utf8.decode(await _fetch(client, '$_data/blocks.json')))
              as List)
        block['name']: block,
    };
    final mapSets =
        jsonDecode(utf8.decode(await _fetch(client, _mapColors))) as Map;
    final mapTones = <String, Map>{};
    for (final set in mapSets.values) {
      for (final block in (set['blocks'] as Map).values) {
        final versions = block['validVersions'] as Map;
        // This revision lists blocks through 1.20. Newer blocks can still
        // participate in front mode when this source has no map color.
        var version = versions['1.20'];
        while (version is String) {
          version = versions[version.substring(1)];
        }
        final name = version?['NBTName'] as String?;
        final axis = version?['NBTArgs']?['axis'];
        if (catalog.containsKey(name) &&
            (axis == null || axis == 'y') &&
            block['supportBlockMandatory'] != true) {
          if (mapTones.containsKey(name)) {
            throw FormatException('Ambiguous map color for $name');
          }
          mapTones[name!] = set['tonesRGB'] as Map;
        }
      }
    }

    final textureDirectory = await Directory(
      'assets/blocks/textures',
    ).create(recursive: true);
    final palette = await Future.wait(
      catalog.entries.map((entry) async {
        final name = entry.key;
        final id = 'minecraft:$name';
        final block = blocks[name];
        final tones = mapTones[name];
        if (block == null || block['boundingBox'] != 'block') {
          throw FormatException('Missing solid block for $id');
        }
        final mapRgb = tones == null ? null : _pack(tones['light']);
        if (mapRgb != null &&
            (mapShade(mapRgb, 0) != _pack(tones!['normal']) ||
                mapShade(mapRgb, -1) != _pack(tones['dark']))) {
          throw FormatException('Unexpected Java map tones for $id');
        }

        final textureName = _frontTextures[name] ?? name;
        final textureBytes = await _fetch(
          client,
          '$_textures/$textureName.png',
        );
        final texture = img.decodePng(textureBytes);
        if (texture == null) throw FormatException('Invalid texture for $id');
        final sums = [0.0, 0.0, 0.0];
        for (final pixel in texture) {
          if (texture.hasAlpha && pixel.aNormalized != 1) {
            throw FormatException('Transparent texture for $id');
          }
          sums[0] += pixel.rNormalized;
          sums[1] += pixel.gNormalized;
          sums[2] += pixel.bNormalized;
        }
        final pixels = texture.width * texture.height;
        final rgb = _pack([
          for (final sum in sums) (255 * sum / pixels).round(),
        ]);
        // Animated block textures stack square frames vertically.
        final thumbnail =
            texture.height > texture.width &&
                texture.height % texture.width == 0
            ? img.encodePng(
                img.copyCrop(
                  texture,
                  x: 0,
                  y: 0,
                  width: texture.width,
                  height: texture.width,
                ),
              )
            : textureBytes;
        await File(
          '${textureDirectory.path}/$name.png',
        ).writeAsBytes(thumbnail);
        return {
          'id': id,
          'name': entry.value,
          'hex': '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}',
          if (mapRgb != null) 'mapRgb': mapRgb,
        };
      }),
    );

    await File(
      'assets/blocks/generated_palette.json',
    ).writeAsString('${const JsonEncoder.withIndent('  ').convert(palette)}\n');
  } finally {
    client.close(force: true);
  }
}

String _feminineColor(String concreteName) {
  final color = concreteName.substring('Concreto '.length);
  return switch (color) {
    'gris claro' => 'gris clara',
    'amarillo' ||
    'blanco' ||
    'morado' ||
    'negro' ||
    'rojo' => '${color.substring(0, color.length - 1)}a',
    _ => color,
  };
}

int _pack(List<dynamic> rgb) =>
    ((rgb[0] as int) << 16) | ((rgb[1] as int) << 8) | (rgb[2] as int);

Future<Uint8List> _fetch(HttpClient client, String url) async {
  final request = await client.getUrl(Uri.parse(url));
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
  }
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in response.timeout(const Duration(seconds: 20))) {
    bytes.add(chunk);
  }
  return bytes.takeBytes();
}
