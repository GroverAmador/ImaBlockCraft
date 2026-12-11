import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'core/data/app_database.dart';
import 'core/app_language.dart';
import 'core/app_settings.dart';
import 'core/models.dart';
import 'core/widgets/block_thumbnail.dart';
import 'features/conversion/image_conversion.dart';
import 'features/conversion/mosaic_canvas.dart';
import 'features/conversion/mosaic_raster.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final paletteProvider = FutureProvider<List<MinecraftBlock>>(
  (ref) => ref.watch(databaseProvider).loadConversionPalette(),
);

final projectsProvider = StreamProvider<List<Project>>(
  (ref) => ref.watch(databaseProvider).watchProjects(),
);

class ImaBlockCraft extends ConsumerWidget {
  const ImaBlockCraft({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider).value ?? defaultAppSettings;
    const seed = Color(0xFF29785D);
    return MaterialApp(
      title: 'ImaBlockCraft',
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(settings.english ? 'en' : 'es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const _Projects(),
    );
  }
}

class _ProjectEditor extends ConsumerStatefulWidget {
  const _ProjectEditor({this.projectId});

  final int? projectId;

  @override
  ConsumerState<_ProjectEditor> createState() => _ProjectEditorState();
}

class _ProjectEditorState extends ConsumerState<_ProjectEditor> {
  Uint8List? _image;
  BlockMosaic? _mosaic;
  int _resolution = 64;
  ConversionOptions _options = const ConversionOptions(mode: MosaicMode.map);
  bool _busy = false;
  (String, String)? _status;
  String? _projectName;

  @override
  void initState() {
    super.initState();
    if (widget.projectId case final id?) unawaited(_openProject(id));
  }

  Future<void> _run(
    Future<void> Function() task,
    (String, String) error,
  ) async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await task();
    } catch (_) {
      if (mounted) setState(() => _status = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick() => _run(
    () async {
      final selected = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (!mounted) return;
      if (selected == null) {
        setState(() => _status = ('Selección cancelada', 'Selection canceled'));
        return;
      }
      final bytes = await selected.readAsBytes();
      if (!mounted) return;
      await _convert(image: bytes);
      if (mounted) _image = bytes;
    },
    (
      'No se pudo abrir la imagen. Prueba con un PNG o JPEG válido.',
      'Could not open the image. Try a valid PNG or JPEG.',
    ),
  );

  Future<void> _convert({
    Uint8List? image,
    ConversionOptions? options,
    int? resolution,
  }) async {
    final bytes = image ?? _image;
    if (bytes == null) return;
    final palette = await ref.read(paletteProvider.future);
    if (!mounted) return;
    final settings = options ?? _options;
    final mosaic = await convertImage(
      bytes,
      resolution ?? _resolution,
      palette,
      options: settings,
    );
    if (mounted) {
      setState(() {
        _options = settings;
        if (resolution != null) _resolution = resolution;
        _mosaic = mosaic;
      });
    }
  }

  Future<void> _configureResolution() async {
    final resolution = await showDialog<int>(
      context: context,
      builder: (context) => _ResolutionDialog(_resolution),
    );
    if (!mounted || resolution == null || resolution == _resolution) return;
    if (_image == null) {
      setState(() => _resolution = resolution);
      return;
    }
    await _run(() => _convert(resolution: resolution), (
      'No se pudo convertir la imagen con ese tamaño.',
      'Could not convert the image at that size.',
    ));
  }

  Future<void> _configure() async {
    final options = await showDialog<ConversionOptions>(
      context: context,
      builder: (context) => _ConversionDialog(_options),
    );
    if (!mounted || options == null) return;
    if (_image == null) {
      setState(() => _options = options);
      return;
    }
    await _run(() => _convert(options: options), (
      'No se pudo aplicar los ajustes.',
      'Could not apply the settings.',
    ));
  }

  Future<void> _save() async {
    final mosaic = _mosaic;
    if (mosaic == null) return;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _ProjectNameDialog(),
    );
    if (!mounted || name == null) return;
    await _run(() async {
      await ref.read(databaseProvider).saveProject(name, mosaic);
      if (mounted) {
        setState(() => _status = ('Proyecto guardado', 'Project saved'));
      }
    }, ('No se pudo guardar el proyecto.', 'Could not save the project.'));
  }

  Future<void> _openProject(int id) => _run(() async {
    final project = await ref.read(databaseProvider).openProject(id);
    if (project == null) throw StateError('Proyecto inexistente');
    if (!mounted) return;
    setState(() {
      _image = null;
      _mosaic = project.mosaic;
      _projectName = project.name;
      _resolution = project.mosaic.width > project.mosaic.height
          ? project.mosaic.width
          : project.mosaic.height;
    });
  }, ('No se pudo abrir el proyecto.', 'Could not open the project.'));

  @override
  Widget build(BuildContext context) {
    final mosaic = _mosaic;
    final status = _status;
    final statusText = status == null ? null : context.tr(status.$1, status.$2);
    if (widget.projectId case final id? when mosaic == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Proyecto guardado', 'Saved project')),
        ),
        body: Center(
          child: _busy
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      statusText ??
                          context.tr(
                            'No se pudo abrir el proyecto.',
                            'Could not open the project.',
                          ),
                    ),
                    TextButton(
                      onPressed: () => _openProject(id),
                      child: Text(context.tr('Reintentar', 'Retry')),
                    ),
                  ],
                ),
        ),
      );
    }
    final palette = ref.watch(paletteProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _projectName ?? context.tr('Nuevo proyecto', 'New project'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _pick,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(context.tr('Importar', 'Import')),
                ),
                OutlinedButton(
                  onPressed: _busy || (_image == null && mosaic != null)
                      ? null
                      : _configureResolution,
                  child: Text(
                    context.tr('$_resolution bloques', '$_resolution blocks'),
                  ),
                ),
                OutlinedButton(
                  onPressed: _busy || mosaic == null ? null : _save,
                  child: Text(context.tr('Guardar', 'Save')),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : _configure,
                  icon: const Icon(Icons.tune),
                  label: Text(_modeLabel(context, _options.mode)),
                ),
              ],
            ),
            if (_busy) const LinearProgressIndicator(),
            if (statusText != null) Text(statusText),
            Expanded(
              child: mosaic != null
                  ? MosaicCanvas(key: ObjectKey(mosaic), mosaic: mosaic)
                  : palette.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => Center(
                        child: TextButton(
                          onPressed: () => ref.invalidate(paletteProvider),
                          child: Text(
                            context.tr(
                              'Reintentar cargar el catálogo',
                              'Retry loading the catalog',
                            ),
                          ),
                        ),
                      ),
                      data: (_) => Center(
                        child: Text(
                          context.tr(
                            'Importa una imagen PNG o JPEG',
                            'Import a PNG or JPEG image',
                          ),
                        ),
                      ),
                    ),
            ),
            if (mosaic != null)
              ListTile(
                title: Text(
                  '${mosaic.width} × ${mosaic.height} · '
                  '${context.tr('${mosaic.total} bloques', '${mosaic.total} blocks')}',
                ),
                subtitle: Text(
                  mosaic.elevations == null
                      ? _modeLabel(context, mosaic.mode)
                      : context.tr(
                          'Mapa con relieve · Norte arriba',
                          'Relief map · North is up',
                        ),
                ),
                trailing: TextButton(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (context) => _Materials(mosaic),
                      ),
                    );
                  },
                  child: Text(context.tr('Materiales', 'Materials')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _modeLabel(BuildContext context, MosaicMode mode) =>
    mode == MosaicMode.map
    ? context.tr('Mapa', 'Map')
    : context.tr('De frente', 'Front view');

class _ResolutionDialog extends StatefulWidget {
  const _ResolutionDialog(this.resolution);

  final int resolution;

  @override
  State<_ResolutionDialog> createState() => _ResolutionDialogState();
}

class _ResolutionDialogState extends State<_ResolutionDialog> {
  final _form = GlobalKey<FormState>();
  late String _value = widget.resolution.toString();

  void _apply() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, int.parse(_value.trim()));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Tamaño del mosaico', 'Mosaic size')),
    content: Form(
      key: _form,
      child: TextFormField(
        initialValue: _value,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: context.tr(
            'Bloques en el lado mayor',
            'Blocks on the longest side',
          ),
          helperText: context.tr(
            'De $minResolution a $maxResolution',
            'From $minResolution to $maxResolution',
          ),
        ),
        onChanged: (value) => _value = value,
        onFieldSubmitted: (_) => _apply(),
        validator: (value) {
          final size = int.tryParse(value?.trim() ?? '', radix: 10);
          if (size == null || size < minResolution || size > maxResolution) {
            return context.tr(
              'Escribe un entero de $minResolution a $maxResolution',
              'Enter a whole number from $minResolution to $maxResolution',
            );
          }
          return null;
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Cancelar', 'Cancel')),
      ),
      FilledButton(
        onPressed: _apply,
        child: Text(context.tr('Aplicar', 'Apply')),
      ),
    ],
  );
}

class _ConversionDialog extends StatefulWidget {
  const _ConversionDialog(this.options);

  final ConversionOptions options;

  @override
  State<_ConversionDialog> createState() => _ConversionDialogState();
}

class _ConversionDialogState extends State<_ConversionDialog> {
  late var _mode = widget.options.mode;
  late var _relief = widget.options.reliefLimit.toDouble();
  late var _saturation = widget.options.saturation;
  late var _hue = widget.options.hue;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Ajustes de conversión', 'Conversion settings')),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButton<MosaicMode>(
          value: _mode,
          items: [
            for (final mode in MosaicMode.values)
              DropdownMenuItem(
                value: mode,
                child: Text(_modeLabel(context, mode)),
              ),
          ],
          onChanged: (mode) => setState(() => _mode = mode!),
        ),
        if (_mode == MosaicMode.map) ...[
          Text(
            _relief == 0
                ? context.tr('Mapa plano', 'Flat map')
                : '${context.tr('Relieve máximo', 'Maximum relief')} · ${_relief.round()}',
          ),
          Slider(
            value: _relief,
            max: 16,
            divisions: 16,
            label: '${_relief.round()}',
            onChanged: (value) => setState(() => _relief = value),
          ),
          if (_relief > 0)
            Text(
              context.tr(
                'Coloca una fila de referencia a altura 0 al norte.',
                'Place a reference row at height 0 to the north.',
              ),
            ),
        ],
        Text(
          '${context.tr('Saturación', 'Saturation')} · ${(_saturation * 100).round()} %',
        ),
        Slider(
          value: _saturation,
          max: 2,
          divisions: 20,
          onChanged: (value) => setState(() => _saturation = value),
        ),
        Text('${context.tr('Matiz', 'Hue')} · ${_hue.round()}°'),
        Slider(
          value: _hue,
          min: -180,
          max: 180,
          divisions: 72,
          onChanged: (value) => setState(() => _hue = value),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Cancelar', 'Cancel')),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          ConversionOptions(
            mode: _mode,
            reliefLimit: _relief.round(),
            saturation: _saturation,
            hue: _hue,
          ),
        ),
        child: Text(context.tr('Aplicar', 'Apply')),
      ),
    ],
  );
}

class _ProjectNameDialog extends StatefulWidget {
  const _ProjectNameDialog();

  @override
  State<_ProjectNameDialog> createState() => _ProjectNameDialogState();
}

class _ProjectNameDialogState extends State<_ProjectNameDialog> {
  String _name = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Guardar proyecto', 'Save project')),
    content: TextField(
      autofocus: true,
      maxLength: 80,
      decoration: InputDecoration(labelText: context.tr('Nombre', 'Name')),
      onChanged: (value) => setState(() => _name = value.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Cancelar', 'Cancel')),
      ),
      FilledButton(
        onPressed: _name.isEmpty ? null : () => Navigator.pop(context, _name),
        child: Text(context.tr('Guardar', 'Save')),
      ),
    ],
  );
}

class _Materials extends StatelessWidget {
  const _Materials(this.mosaic);

  final BlockMosaic mosaic;

  @override
  Widget build(BuildContext context) {
    final entries = mosaic.materials.entries.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr(
            'Materiales · ${mosaic.total} bloques',
            'Materials · ${mosaic.total} blocks',
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final entry = entries[index];
          final style = mosaic.styles[entry.key];
          final share = 100 * entry.value / mosaic.total;
          final percent = share < 0.1
              ? '< 0.1 %'
              : '${share.toStringAsFixed(1)} %';
          final count = entry.value == 1
              ? context.tr('1 bloque', '1 block')
              : context.tr('${entry.value} bloques', '${entry.value} blocks');
          return Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              isThreeLine: true,
              leading: BlockThumbnail(id: entry.key, rgb: style?.rgb),
              title: Text(context.blockName(entry.key, style?.name)),
              subtitle: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(entry.key), Text('$count · $percent')],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Projects extends ConsumerWidget {
  const _Projects();

  void _openEditor(BuildContext context, {int? projectId}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => _ProjectEditor(projectId: projectId)),
    );
  }

  Future<void> _openSettings(BuildContext context, WidgetRef ref) async {
    final current = ref.read(appSettingsProvider).value ?? defaultAppSettings;
    final settings = await showDialog<AppSettings>(
      context: context,
      builder: (context) => _SettingsDialog(current),
    );
    if (!context.mounted || settings == null || settings == current) return;
    try {
      await ref.read(appSettingsProvider.notifier).save(settings);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'No se pudieron guardar los ajustes.',
              'Could not save the settings.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr('Proyectos guardados', 'Saved projects')),
      actions: [
        IconButton(
          tooltip: context.tr('Ajustes', 'Settings'),
          onPressed: ref.watch(appSettingsProvider).isLoading
              ? null
              : () => _openSettings(context, ref),
          icon: const Icon(Icons.settings),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _openEditor(context),
      tooltip: context.tr('Crear proyecto', 'Create project'),
      child: const Icon(Icons.add),
    ),
    body: ref
        .watch(projectsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(projectsProvider),
              child: Text(
                context.tr(
                  'Reintentar cargar proyectos',
                  'Retry loading projects',
                ),
              ),
            ),
          ),
          data: (projects) => projects.isEmpty
              ? Center(
                  child: Text(
                    context.tr(
                      'Aún no hay proyectos guardados',
                      'No saved projects yet',
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    final date = MaterialLocalizations.of(
                      context,
                    ).formatShortDate(project.createdAt.toLocal());
                    return Card(
                      key: ValueKey(project.id),
                      child: ListTile(
                        leading: _ProjectThumbnail(
                          database: ref.read(databaseProvider),
                          projectId: project.id,
                        ),
                        title: Text(project.name),
                        subtitle: Text(
                          '${project.width} × ${project.height} · $date',
                        ),
                        onTap: () =>
                            _openEditor(context, projectId: project.id),
                        trailing: IconButton(
                          tooltip: context.tr(
                            'Eliminar ${project.name}',
                            'Delete ${project.name}',
                          ),
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final database = ref.read(databaseProvider);
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(
                                  context.tr(
                                    '¿Eliminar ${project.name}?',
                                    'Delete ${project.name}?',
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(
                                      context.tr('Cancelar', 'Cancel'),
                                    ),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(
                                      context.tr('Eliminar', 'Delete'),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed != true || !context.mounted) return;
                            try {
                              await database.deleteProject(project.id);
                            } catch (_) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr(
                                      'No se pudo eliminar el proyecto',
                                      'Could not delete the project',
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
  );
}

class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog(this.settings);

  final AppSettings settings;

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late bool _darkMode = widget.settings.darkMode;
  late bool _english = widget.settings.english;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Ajustes', 'Settings')),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('Modo oscuro', 'Dark mode')),
          value: _darkMode,
          onChanged: (value) => setState(() => _darkMode = value),
        ),
        DropdownButtonFormField<bool>(
          initialValue: _english,
          decoration: InputDecoration(
            labelText: context.tr('Idioma', 'Language'),
          ),
          items: const [
            DropdownMenuItem(value: false, child: Text('Español')),
            DropdownMenuItem(value: true, child: Text('English')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _english = value);
          },
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Cancelar', 'Cancel')),
      ),
      FilledButton(
        onPressed: () =>
            Navigator.pop(context, (darkMode: _darkMode, english: _english)),
        child: Text(context.tr('Aplicar', 'Apply')),
      ),
    ],
  );
}

class _ProjectThumbnail extends StatefulWidget {
  const _ProjectThumbnail({required this.database, required this.projectId});

  final AppDatabase database;
  final int projectId;

  @override
  State<_ProjectThumbnail> createState() => _ProjectThumbnailState();
}

class _ProjectThumbnailState extends State<_ProjectThumbnail> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    unawaited(_loadImage());
  }

  Future<void> _loadImage() async {
    try {
      final project = await widget.database.openProject(widget.projectId);
      if (project == null || !mounted) return;
      final image = await rasterizeMosaic(project.mosaic, maxSide: 96);
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() => _image = image);
    } catch (_) {
      // Keep the placeholder if this project cannot be read.
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 64,
    height: 48,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: _image == null
            ? const Icon(Icons.image_outlined)
            : RawImage(
                image: _image,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
              ),
      ),
    ),
  );
}
