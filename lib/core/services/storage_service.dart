import 'package:get_storage/get_storage.dart';

class StorageService {
  StorageService() : _box = GetStorage();
  final GetStorage _box;

  List<Map<String, dynamic>> readList(String key) {
    final value = _box.read(key);
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) =>
      _box.write(key, value);
  T? read<T>(String key) => _box.read<T>(key);
  Future<void> write(String key, dynamic value) => _box.write(key, value);
  Future<void> remove(String key) => _box.remove(key);
}
