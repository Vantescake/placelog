import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/media/media_storage_repository.dart';
import '../../../data/places/place.dart';

part 'photo_upload_event.dart';
part 'photo_upload_state.dart';

/// Завантаження фото закладу у хмарне сховище (FR-09, завдання 8).
///
/// Форма надсилає [PhotoUploadRequested] з вибраним файлом, BLoC
/// перевіряє розмір і тип, завантажує файл через [MediaStorageRepository]
/// і повертає [PlacePhoto] з посиланням і метаданими. Ці метадані форма
/// додає до закладу, і вони зберігаються у Firestore разом із ним.
class PhotoUploadBloc extends Bloc<PhotoUploadEvent, PhotoUploadState> {
  final MediaStorageRepository _storage;
  final String userId;

  PhotoUploadBloc(this._storage, {required this.userId})
    : super(const PhotoUploadIdle()) {
    on<PhotoUploadRequested>(_onUploadRequested);
    on<PhotoUploadDiscarded>(_onDiscarded);
  }

  Future<void> _onUploadRequested(
    PhotoUploadRequested event,
    Emitter<PhotoUploadState> emit,
  ) async {
    if (state is PhotoUploading) return;

    final image = event.image;
    if (image.size > MediaStorageRepository.maxFileSize) {
      emit(const PhotoUploadFailure('Файл більший за 5 МБ.'));
      return;
    }
    if (!MediaStorageRepository.allowedTypes.contains(image.contentType)) {
      emit(const PhotoUploadFailure('Підтримуються лише JPEG, PNG і WebP.'));
      return;
    }

    emit(PhotoUploading(image.fileName));
    try {
      final ext = image.contentType.split('/').last;
      final stored = await _storage.upload(
        path:
            'users/$userId/places/${DateTime.now().millisecondsSinceEpoch}.$ext',
        file: image,
      );
      emit(
        PhotoUploadSuccess(
          PlacePhoto(
            url: stored.url,
            path: stored.path,
            size: stored.size,
            contentType: stored.contentType,
            uploadedAt: DateTime.now(),
          ),
        ),
      );
    } on StorageFailure catch (e) {
      emit(PhotoUploadFailure(e.message));
    }
  }

  /// Фото прибрали з форми нового закладу до збереження — видаляємо файл.
  Future<void> _onDiscarded(
    PhotoUploadDiscarded event,
    Emitter<PhotoUploadState> emit,
  ) async {
    if (!event.photo.isStored) return;
    await _storage.delete(event.photo.path).catchError((_) {});
  }
}
