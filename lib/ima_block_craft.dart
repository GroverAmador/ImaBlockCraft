import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'core/data/app_database.dart';
import 'core/models.dart';
import 'core/widgets/block_thumbnail.dart';
import 'features/conversion/image_conversion.dart';
import 'features/conversion/mosaic_canvas.dart';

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

class ImaBlockCraft extends StatelessWidget {
  const ImaBlockCraft({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ImaBlockCraft',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF29785D)),
    home: const _Projects(),
  );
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
  String? _status;
  String? _projectName;

  @override
  void initState() {
    super.initState();
    if (widget.projectId case final id?) unawaited(_openProject(id));
  }

  Future<void> _run(Future<void> Function() task, String error) async {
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

  Future<void> _pick() => _run(() async {
    final selected = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (!mounted) return;
    if (selected == null) {
      setState(() => _status = 'Selección cancelada');
      return;
    }
    final bytes = await selected.readAsBytes();
    if (!mounted) return;
    await _convert(image: bytes);
    if (mounted) _image = bytes;
  }, 'No se pudo abrir la imagen. Prueba con un PNG o JPEG válido.');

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
    await _run(
      () => _convert(resolution: resolution),
      'No se pudo convertir la imagen con ese tamaño.',
    );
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
    await _run(
      () => _convert(options: options),
      'No se pudo aplicar los ajustes.',
    );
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
      if (mounted) setState(() => _status = 'Proyecto guardado');
    }, 'No se pudo guardar el proyecto.');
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
  }, 'No se pudo abrir el proyecto.');

  @override
  Widget build(BuildContext context) {
    final mosaic = _mosaic;
    if (widget.projectId case final id? when mosaic == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Proyecto guardado')),
        body: Center(
          child: _busy
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_status ?? 'No se pudo abrir el proyecto.'),
                    TextButton(
                      onPressed: () => _openProject(id),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
        ),
      );
    }
    final palette = ref.watch(paletteProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_projectName ?? 'Nuevo proyecto')),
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
                  label: const Text('Importar'),
                ),
                OutlinedButton(
                  onPressed: _busy || (_image == null && mosaic != null)
                      ? null
                      : _configureResolution,
                  child: Text('$_resolution bloques'),
                ),
                OutlinedButton(
                  onPressed: _busy || mosaic == null ? null : _save,
                  child: const Text('Guardar'),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : _configure,
                  icon: const Icon(Icons.tune),
                  label: Text(_modeLabel(_options.mode)),
                ),
              ],
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_status case final status?) Text(status),
            Expanded(
              child: mosaic != null
                  ? MosaicCanvas(key: ObjectKey(mosaic), mosaic: mosaic)
                  : palette.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => Center(
                        child: TextButton(
                          onPressed: () => ref.invalidate(paletteProvider),
                          child: const Text('Reintentar cargar el catálogo'),
                        ),
                      ),
                      data: (_) => const Center(
                        child: Text('Importa una imagen PNG o JPEG'),
                      ),
                    ),
            ),
            if (mosaic != null)
              ListTile(
                title: Text(
                  '${mosaic.width} × ${mosaic.height} · ${mosaic.total} bloques',
                ),
                subtitle: Text(
                  mosaic.elevations == null
                      ? _modeLabel(mosaic.mode)
                      : 'Mapa con relieve · Norte arriba',
                ),
                trailing: TextButton(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (context) => _Materials(mosaic),
                      ),
                    );
                  },
                  child: const Text('Materiales'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _modeLabel(MosaicMode mode) =>
    mode == MosaicMode.map ? 'Mapa' : 'De frente';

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
    title: const Text('Tamaño del mosaico'),
    content: Form(
      key: _form,
      child: TextFormField(
        initialValue: _value,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Bloques en el lado mayor',
          helperText: 'De $minResolution a $maxResolution',
        ),
        onChanged: (value) => _value = value,
        onFieldSubmitted: (_) => _apply(),
        validator: (value) {
          final size = int.tryParse(value?.trim() ?? '', radix: 10);
          if (size == null || size < minResolution || size > maxResolution) {
            return 'Escribe un entero de $minResolution a $maxResolution';
          }
          return null;
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _apply, child: const Text('Aplicar')),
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
    title: const Text('Ajustes de conversión'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButton<MosaicMode>(
          value: _mode,
          items: [
            for (final mode in MosaicMode.values)
              DropdownMenuItem(value: mode, child: Text(_modeLabel(mode))),
          ],
          onChanged: (mode) => setState(() => _mode = mode!),
        ),
        if (_mode == MosaicMode.map) ...[
          Text(
            _relief == 0 ? 'Mapa plano' : 'Relieve máximo · ${_relief.round()}',
          ),
          Slider(
            value: _relief,
            max: 16,
            divisions: 16,
            label: '${_relief.round()}',
            onChanged: (value) => setState(() => _relief = value),
          ),
          if (_relief > 0)
            const Text('Coloca una fila de referencia a altura 0 al norte.'),
        ],
        Text('Saturación · ${(_saturation * 100).round()} %'),
        Slider(
          value: _saturation,
          max: 2,
          divisions: 20,
          onChanged: (value) => setState(() => _saturation = value),
        ),
        Text('Matiz · ${_hue.round()}°'),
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
        child: const Text('Cancelar'),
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
        child: const Text('Aplicar'),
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
    title: const Text('Guardar proyecto'),
    content: TextField(
      autofocus: true,
      maxLength: 80,
      decoration: const InputDecoration(labelText: 'Nombre'),
      onChanged: (value) => setState(() => _name = value.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _name.isEmpty ? null : () => Navigator.pop(context, _name),
        child: const Text('Guardar'),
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
      appBar: AppBar(title: Text('Materiales · ${mosaic.total} bloques')),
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
              ? '1 bloque'
              : '${entry.value} bloques';
          return Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              isThreeLine: true,
              leading: BlockThumbnail(id: entry.key, rgb: style?.rgb),
              title: Text(style?.name ?? entry.key),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Proyectos guardados')),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _openEditor(context),
      tooltip: 'Crear proyecto',
      child: const Icon(Icons.add),
    ),
    body: ref
        .watch(projectsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(projectsProvider),
              child: const Text('Reintentar cargar proyectos'),
            ),
          ),
          data: (projects) => projects.isEmpty
              ? const Center(child: Text('Aún no hay proyectos guardados'))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    final date = MaterialLocalizations.of(
                      context,
                    ).formatShortDate(project.createdAt.toLocal());
                    return ListTile(
                      title: Text(project.name),
                      subtitle: Text(
                        '${project.width} × ${project.height} · $date',
                      ),
                      onTap: () => _openEditor(context, projectId: project.id),
                      trailing: IconButton(
                        tooltip: 'Eliminar ${project.name}',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final database = ref.read(databaseProvider);
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('¿Eliminar ${project.name}?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Eliminar'),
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
                              const SnackBar(
                                content: Text(
                                  'No se pudo eliminar el proyecto',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
        ),
  );
}
