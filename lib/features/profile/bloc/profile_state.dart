part of 'profile_bloc.dart';

enum ProfileStatus { initial, loading, ready, saving }

/// Результат останньої дії для банера над кнопкою «Зберегти зміни».
final class ProfileMessage {
  final String text;
  final bool isError;

  const ProfileMessage(this.text) : isError = false;

  const ProfileMessage.error(this.text) : isError = true;
}

final class ProfileState {
  final ProfileStatus status;

  /// Дані з Firebase Authentication (uid, email, ім'я, фото).
  final AppUser? user;

  /// Документ `users/{uid}` з Firestore (місто, шлях аватара).
  final UserProfile? profile;
  final ProfileMessage? message;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.profile,
    this.message,
  });

  bool get isSaving => status == ProfileStatus.saving;
  String get city => profile?.city ?? '';

  /// Повідомлення показується лише до наступної дії, тому
  /// [message] не переноситься з попереднього стану.
  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    UserProfile? profile,
    ProfileMessage? message,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      profile: profile ?? this.profile,
      message: message,
    );
  }
}
