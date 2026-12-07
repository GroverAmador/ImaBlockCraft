import 'package:material_ui/material_ui.dart';

class BlockThumbnail extends StatelessWidget {
  const BlockThumbnail({super.key, required this.id, this.rgb});

  final String id;
  final int? rgb;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: rgb == null
          ? Theme.of(context).colorScheme.surfaceContainerHighest
          : Color(0xFF000000 | rgb!),
    );
    final match = RegExp(r'^minecraft:([a-z0-9_]+)$').firstMatch(id);
    return SizedBox.square(
      dimension: 40,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: match == null
            ? fallback
            : Image.asset(
                'assets/blocks/textures/${match.group(1)}.png',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.none,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
