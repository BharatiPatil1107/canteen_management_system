import 'package:get_storage/get_storage.dart';

abstract class AppStorage {
  T? read<T>(String key);
  Future<void> write(String key, dynamic value);
  Future<void> remove(String key);
  Future<void> erase();
}

class GetStorageAdapter implements AppStorage {
  final GetStorage _box;

  GetStorageAdapter([GetStorage? box]) : _box = box ?? GetStorage();

  @override
  T? read<T>(String key) => _box.read<T>(key);

  @override
  Future<void> write(String key, dynamic value) => _box.write(key, value);

  @override
  Future<void> remove(String key) => _box.remove(key);

  @override
  Future<void> erase() => _box.erase();
}

class InMemoryStorage implements AppStorage {
  final Map<String, dynamic> _store = {};

  @override
  T? read<T>(String key) => _store[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> erase() async {
    _store.clear();
  }
}
