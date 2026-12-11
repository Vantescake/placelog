part of 'photo_upload_bloc.dart';

sealed class PhotoUploadEvent {
  const PhotoUploadEvent();
}

/// Користувач вибрав фото з галереї чи камери.
final class PhotoUploadRequested extends PhotoUploadEvent {
  final PickedImage image;

  const PhotoUploadRequested(this.image);
}

/// Щойно завантажене фото прибрали з форми нового закладу.
final class PhotoUploadDiscarded extends PhotoUploadEvent {
  final PlacePhoto photo;

  const PhotoUploadDiscarded(this.photo);
}
