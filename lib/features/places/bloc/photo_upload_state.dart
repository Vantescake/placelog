part of 'photo_upload_bloc.dart';

sealed class PhotoUploadState {
  const PhotoUploadState();
}

final class PhotoUploadIdle extends PhotoUploadState {
  const PhotoUploadIdle();
}

final class PhotoUploading extends PhotoUploadState {
  final String fileName;

  const PhotoUploading(this.fileName);
}

final class PhotoUploadSuccess extends PhotoUploadState {
  final PlacePhoto photo;

  const PhotoUploadSuccess(this.photo);
}

final class PhotoUploadFailure extends PhotoUploadState {
  final String message;

  const PhotoUploadFailure(this.message);
}
