// settings_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/network/api_client.dart';

const _storage = FlutterSecureStorage();

final darkModeProvider = StateNotifierProvider<DarkModeNotifier, bool>((ref) {
  return DarkModeNotifier();
});

class DarkModeNotifier extends StateNotifier<bool> {
  DarkModeNotifier() : super(false) { _load(); }

  Future<void> _load() async {
    final v = await _storage.read(key: 'dark_mode');
    state = v == 'true';
  }

  Future<void> toggle() async {
    state = !state;
    await _storage.write(key: 'dark_mode', value: state.toString());
  }
}
