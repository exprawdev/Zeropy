
import '../datasources/local/local_data_source.dart';

class LocalRepositoryImpl {
  LocalRepositoryImpl(this.localDataSource);

  final LocalDataSource localDataSource;

  Future<void> saveString(String key, String value) {
    return localDataSource.saveString(key, value);
  }

  Future<String?> getString(String key) {
    return localDataSource.getString(key);
  }

  Future<void> saveBool(String key, bool value) {
    return localDataSource.saveBool(key, value);
  }

  Future<bool?> getBool(String key) {
    return localDataSource.getBool(key);
  }

  Future<void> saveJson(
    String key,
    Map<String, dynamic> value,
  ) {
    return localDataSource.saveJson(key, value);
  }

  Future<Map<String, dynamic>?> getJson(String key) {
    return localDataSource.getJson(key);
  }

  Future<void> remove(String key) {
    return localDataSource.remove(key);
  }

  Future<void> clear() {
    return localDataSource.clear();
  }
}
