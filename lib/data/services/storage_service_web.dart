import 'package:web/web.dart' as web;
import 'storage_service.dart';

class _WebStorageService implements StorageService {
  @override
  Future<String?> read(String key) async {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      web.window.localStorage.setItem(key, value);
    } catch (_) {
      // Ignore storage quota errors in private mode.
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      web.window.localStorage.removeItem(key);
    } catch (_) {
      // Ignore.
    }
  }
}

StorageService createStorageService() => _WebStorageService();
