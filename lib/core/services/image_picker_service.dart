import 'package:image_picker/image_picker.dart';

import '../../data/media/media_storage_repository.dart';

/// Вибір фото з галереї або камери через плагін image_picker.
///
/// У вебі «галерея» відкриває системний вибір файлу, а «камера» — камеру
/// пристрою (на телефоні) або той самий вибір файлу (на комп'ютері).
class ImagePickerService {
  final ImagePicker _picker;

  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  /// Повертає `null`, якщо користувач скасував вибір.
  Future<PickedImage?> pick({required bool fromCamera}) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      // Зменшуємо фото перед завантаженням: швидше й менше трафіку.
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    return PickedImage(
      bytes: bytes,
      fileName: file.name,
      contentType: file.mimeType ?? _mimeFromName(file.name),
    );
  }

  static String _mimeFromName(String name) {
    final ext = name.split('.').last.toLowerCase();
    return switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }
}
