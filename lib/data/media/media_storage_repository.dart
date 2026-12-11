import 'dart:typed_data';

/// Помилка хмарного сховища файлів з повідомленням для користувача.
class StorageFailure implements Exception {
  final String message;

  const StorageFailure(this.message);

  @override
  String toString() => 'StorageFailure: $message';
}

/// Файл, вибраний користувачем (галерея чи камера): вміст і тип.
class PickedImage {
  final Uint8List bytes;
  final String fileName;
  final String contentType;

  const PickedImage({
    required this.bytes,
    required this.fileName,
    required this.contentType,
  });

  int get size => bytes.length;
}

/// Результат завантаження: де лежить файл і як його показати.
class StoredFile {
  final String path;
  final String url;
  final int size;
  final String contentType;

  const StoredFile({
    required this.path,
    required this.url,
    required this.size,
    required this.contentType,
  });
}

/// Хмарне сховище файлів (фото закладів і профілю).
///
/// Основна реалізація — [SupabaseStorageRepository] (Supabase Storage через
/// REST API). Інтерфейс дозволяє замінити її на Firebase Storage без змін
/// у BLoC-ах.
abstract interface class MediaStorageRepository {
  /// Найбільший дозволений розмір файлу — 5 МБ (FR-09).
  static const maxFileSize = 5 * 1024 * 1024;
  static const allowedTypes = {'image/jpeg', 'image/png', 'image/webp'};

  /// Завантажує файл за шляхом [path] у bucket і повертає посилання.
  Future<StoredFile> upload({required String path, required PickedImage file});

  /// Видаляє файл; відсутній файл не вважається помилкою.
  Future<void> delete(String path);
}
