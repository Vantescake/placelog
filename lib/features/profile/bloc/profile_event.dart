part of 'profile_bloc.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

/// Завантажити профіль користувача, який щойно увійшов.
final class ProfileLoadRequested extends ProfileEvent {
  final AppUser user;

  const ProfileLoadRequested(this.user);
}

/// Firebase оновив дані користувача (наприклад, ім'я одразу після реєстрації).
final class ProfileUserUpdated extends ProfileEvent {
  final AppUser user;

  const ProfileUserUpdated(this.user);
}

/// «Зберегти зміни»: нові ім'я та місто.
final class ProfileSubmitted extends ProfileEvent {
  final String name;
  final String city;

  const ProfileSubmitted({required this.name, required this.city});
}

/// Вибрано готове фото або власне HTTPS-посилання.
final class ProfilePhotoChanged extends ProfileEvent {
  final String url;

  const ProfilePhotoChanged(this.url);
}

/// Вибрано фото з пристрою: завантажити його у хмарне сховище (FR-10).
final class ProfileAvatarUploadRequested extends ProfileEvent {
  final PickedImage image;

  const ProfileAvatarUploadRequested(this.image);
}

/// Вихід з акаунта: забути дані попереднього користувача.
final class ProfileCleared extends ProfileEvent {
  const ProfileCleared();
}
