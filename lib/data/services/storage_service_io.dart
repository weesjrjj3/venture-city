import 'dart:io';
import 'storage_service.dart';

class _IoStorageService implements StorageService {
  File? _resolveFile(String key) {
    try {
      // On iOS sandbox, HOME/Documents is the persistent app Documents dir.
      final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
      if (home == null || home.isEmpty) return null;
      final dir = Directory('$home${Platform.pathSeparator}Documents${Platform.pathSeparator}venture_city');
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      final safeKey = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      return File('${dir.path}${Platform.pathSeparator}$safeKey.json');
    } catch (_) {
      return null;
    }
  }

  final Map<String, String> _fallback = {};

  @override
  Future<String?> read(String key) async {
    final file = _resolveFile(key);
    if (file == null) return _fallback[key];
    try {
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (_) {}
    return _fallback[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _fallback[key] = value;
    final file = _resolveFile(key);
    if (file == null) return;
    try {
      await file.writeAsString(value);
    } catch (_) {}
  }

  @override
  Future<void> remove(String key) async {
    _fallback.remove(key);
    final file = _resolveFile(key);
    if (file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}

StorageService createStorageService() => _IoStorageService();
