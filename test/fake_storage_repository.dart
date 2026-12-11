import 'dart:convert';

import 'package:placelog/data/media/media_storage_repository.dart';

/// Сховище файлів у пам'яті: замість хмари повертає data:-посилання.
class FakeStorageRepository implements MediaStorageRepository {
  final files = <String, PickedImage>{};

  /// Якщо задано, наступне завантаження кине цю помилку.
  StorageFailure? nextFailure;

  @override
  Future<StoredFile> upload({
    required String path,
    required PickedImage file,
  }) async {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    files[path] = file;
    return StoredFile(
      path: path,
      url: 'data:${file.contentType};base64,${base64Encode(file.bytes)}',
      size: file.size,
      contentType: file.contentType,
    );
  }

  @override
  Future<void> delete(String path) async => files.remove(path);
}
