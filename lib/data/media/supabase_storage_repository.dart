import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/supabase_config.dart';
import 'media_storage_repository.dart';

/// [MediaStorageRepository] на Supabase Storage через REST API (пакет http).
///
/// Запити:
/// - `POST   /storage/v1/object/{bucket}/{path}` — завантажити файл;
/// - `DELETE /storage/v1/object/{bucket}/{path}` — видалити файл;
/// - `GET    /storage/v1/object/public/{bucket}/{path}` — публічне посилання.
///
/// Кожен запит містить заголовки `apikey` і `Authorization: Bearer <anon key>`.
/// Доступ визначають політики bucket-а (Storage Policies) у Supabase.
class SupabaseStorageRepository implements MediaStorageRepository {
  final http.Client _client;
  final String baseUrl;
  final String anonKey;
  final String bucket;

  SupabaseStorageRepository({
    http.Client? client,
    this.baseUrl = SupabaseConfig.url,
    this.anonKey = SupabaseConfig.anonKey,
    this.bucket = SupabaseConfig.bucket,
  }) : _client = client ?? http.Client();

  Map<String, String> get _authHeaders => {
    'apikey': anonKey,
    'Authorization': 'Bearer $anonKey',
  };

  Uri _objectUri(String path) =>
      Uri.parse('$baseUrl/storage/v1/object/$bucket/$path');

  /// Посилання на файл у публічному bucket-і (без автентифікації).
  String publicUrl(String path) =>
      '$baseUrl/storage/v1/object/public/$bucket/$path';

  @override
  Future<StoredFile> upload({
    required String path,
    required PickedImage file,
  }) async {
    if (file.size > MediaStorageRepository.maxFileSize) {
      throw const StorageFailure('Файл більший за 5 МБ.');
    }
    if (!MediaStorageRepository.allowedTypes.contains(file.contentType)) {
      throw const StorageFailure('Підтримуються лише JPEG, PNG і WebP.');
    }

    final http.Response response;
    try {
      response = await _client.post(
        _objectUri(path),
        headers: {
          ..._authHeaders,
          'Content-Type': file.contentType,
          'Cache-Control': 'max-age=31536000',
        },
        body: file.bytes,
      );
    } on Exception {
      throw const StorageFailure(
        'Немає з’єднання зі сховищем. Перевірте мережу.',
      );
    }

    if (response.statusCode != 200) {
      throw StorageFailure(_messageFor(response));
    }
    return StoredFile(
      path: path,
      url: publicUrl(path),
      size: file.size,
      contentType: file.contentType,
    );
  }

  @override
  Future<void> delete(String path) async {
    if (path.isEmpty) return;
    try {
      final response = await _client.delete(
        _objectUri(path),
        headers: _authHeaders,
      );
      if (response.statusCode != 200 && response.statusCode != 404) {
        throw StorageFailure(_messageFor(response));
      }
    } on StorageFailure {
      rethrow;
    } on Exception {
      throw const StorageFailure('Не вдалося видалити файл зі сховища.');
    }
  }

  /// Supabase повертає помилку як JSON `{"statusCode", "error", "message"}`.
  static String _messageFor(http.Response response) {
    String serverMessage = '';
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      serverMessage = '${body['message'] ?? body['error'] ?? ''}';
    } on Object {
      // тіло не JSON — лишаємо загальне повідомлення
    }
    return switch (response.statusCode) {
      415 || 400 when serverMessage.contains('mime') =>
        'Сховище не приймає файли цього типу.',
      401 || 403 => 'Сховище відхилило запит: немає дозволу на запис.',
      413 => 'Файл більший за дозволений розмір (5 МБ).',
      _ => 'Помилка сховища (${response.statusCode}). Спробуйте ще раз.',
    };
  }
}
