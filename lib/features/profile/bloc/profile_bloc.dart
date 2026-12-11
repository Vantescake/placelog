import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/app_services.dart';
import '../../../data/auth/auth_repository.dart';
import '../../../data/media/media_storage_repository.dart';
import '../../../data/profile/user_profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// Завантаження й редагування профілю (FR-04, FR-10).
///
/// Ім'я та фото зберігаються у Firebase Authentication і в документі
/// `users/{uid}` Cloud Firestore, місто — лише у Firestore. Фото з пристрою
/// завантажується у хмарне сховище через [MediaStorageRepository].
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository _authRepository;
  final UserProfileRepository _profileRepository;
  final MediaStorageRepository _storage;

  ProfileBloc(this._authRepository, this._profileRepository, this._storage)
    : super(const ProfileState()) {
    on<ProfileLoadRequested>(_onLoadRequested);
    on<ProfileUserUpdated>((event, emit) {
      if (state.user?.uid != event.user.uid) return;
      emit(state.copyWith(user: event.user, message: state.message));
    });
    on<ProfileSubmitted>(_onSubmitted);
    on<ProfilePhotoChanged>(_onPhotoChanged);
    on<ProfileAvatarUploadRequested>(_onAvatarUploadRequested);
    on<ProfileCleared>((event, emit) => emit(const ProfileState()));
  }

  Future<void> _onLoadRequested(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final user = event.user;
    emit(ProfileState(status: ProfileStatus.loading, user: user));
    try {
      var profile = await _profileRepository.getProfile(user.uid);
      if (profile == null) {
        // Перший вхід: створюємо документ users/{uid} з даних Firebase Auth.
        profile = UserProfile(
          uid: user.uid,
          name: user.name,
          email: user.email,
          photoUrl: user.photoUrl,
        );
        await _profileRepository.saveProfile(profile);
      }
      emit(
        ProfileState(status: ProfileStatus.ready, user: user, profile: profile),
      );
    } on ProfileFailure catch (e) {
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          user: user,
          profile: UserProfile(
            uid: user.uid,
            name: user.name,
            email: user.email,
          ),
          message: ProfileMessage.error(e.message),
        ),
      );
    }
  }

  Future<void> _onSubmitted(
    ProfileSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    final user = state.user;
    final profile = state.profile;
    if (user == null || profile == null || state.isSaving) return;

    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      if (event.name != user.name) {
        await _authRepository.updateProfile(name: event.name);
      }
      final updated = profile.copyWith(name: event.name, city: event.city);
      await _profileRepository.saveProfile(updated);
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: _authRepository.currentUser,
          profile: updated,
          message: const ProfileMessage('Профіль оновлено.'),
        ),
      );
    } on AuthFailure catch (e) {
      _fail(emit, e.message);
    } on ProfileFailure catch (e) {
      _fail(emit, e.message);
    }
  }

  Future<void> _onPhotoChanged(
    ProfilePhotoChanged event,
    Emitter<ProfileState> emit,
  ) async {
    if (state.user == null || state.isSaving) return;
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      await _setAvatar(emit, url: event.url, path: '');
    } on AuthFailure catch (e) {
      _fail(emit, e.message);
    } on ProfileFailure catch (e) {
      _fail(emit, e.message);
    }
  }

  Future<void> _onAvatarUploadRequested(
    ProfileAvatarUploadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final user = state.user;
    if (user == null || state.isSaving) return;
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final ext = event.image.contentType.split('/').last;
      final stored = await _storage.upload(
        path:
            'users/${user.uid}/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext',
        file: event.image,
      );
      await _setAvatar(emit, url: stored.url, path: stored.path);
    } on StorageFailure catch (e) {
      _fail(emit, e.message);
    } on AuthFailure catch (e) {
      _fail(emit, e.message);
    } on ProfileFailure catch (e) {
      _fail(emit, e.message);
    }
  }

  /// Записує нове фото у Firebase Auth і Firestore, видаляє старий файл.
  Future<void> _setAvatar(
    Emitter<ProfileState> emit, {
    required String url,
    required String path,
  }) async {
    final profile = state.profile!;
    await _authRepository.updateProfile(photoUrl: url);
    final updated = profile.copyWith(photoUrl: url, photoPath: path);
    await _profileRepository.saveProfile(updated);
    if (profile.photoPath.isNotEmpty) {
      // Старий аватар більше не потрібен; помилку видалення не показуємо.
      await _storage.delete(profile.photoPath).catchError((_) {});
    }
    await AppServices.analytics.logEvent('profile_photo_changed');
    emit(
      state.copyWith(
        status: ProfileStatus.ready,
        user: _authRepository.currentUser,
        profile: updated,
        message: const ProfileMessage('Фото профілю оновлено.'),
      ),
    );
  }

  void _fail(Emitter<ProfileState> emit, String message) {
    emit(
      state.copyWith(
        status: ProfileStatus.ready,
        message: ProfileMessage.error(message),
      ),
    );
  }
}
