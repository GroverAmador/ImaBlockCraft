import 'package:flutter/widgets.dart';

extension AppLanguage on BuildContext {
  bool get _isEnglish => Localizations.localeOf(this).languageCode == 'en';

  String tr(String spanish, String english) => _isEnglish ? english : spanish;

  String blockName(String id, String? spanish) {
    if (!_isEnglish || !id.startsWith('minecraft:')) return spanish ?? id;
    return id
        .substring('minecraft:'.length)
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
