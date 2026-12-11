import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef AppSettings = ({bool darkMode, bool english});

const defaultAppSettings = (darkMode: false, english: false);

final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

class AppSettingsController extends AsyncNotifier<AppSettings> {
  static const _key = 'appSettings';

  @override
  Future<AppSettings> build() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_key) ?? '';
    return (
      darkMode: stored.startsWith('dark:'),
      english: stored.endsWith(':en'),
    );
  }

  Future<void> save(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      '${settings.darkMode ? 'dark' : 'light'}:${settings.english ? 'en' : 'es'}',
    );
    if (!saved) throw StateError('Unable to save app settings');
    if (ref.mounted) state = AsyncData(settings);
  }
}
