import 'package:cloud_firestore/cloud_firestore.dart';

import '../storage/app_preferences.dart';

/// Дані профілю в документі `users/{uid}` (FR-04, FR-10).
///
/// Ім'я та фото також є у Firebase Authentication, а місто — лише тут.
class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String city;
  final String? photoUrl;

  /// Шлях аватара у сховищі файлів, щоб видалити старий під час заміни.
  final String photoPath;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.city = '',
    this.photoUrl,
    this.photoPath = '',
  });

  UserProfile copyWith({
    String? name,
    String? city,
    String? photoUrl,
    String? photoPath,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      email: email,
      city: city ?? this.city,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  Map<String, Object?> toFirestore() => {
    'name': name,
    'email': email,
    'city': city,
    'photoUrl': photoUrl,
    'photoPath': photoPath,
  };

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const {};
    return UserProfile(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      city: data['city'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      photoPath: data['photoPath'] as String? ?? '',
    );
  }
}

class ProfileFailure implements Exception {
  final String message;

  const ProfileFailure(this.message);
}

/// Доступ до профілів користувачів (колекція `users`).
abstract interface class UserProfileRepository {
  /// Профіль або `null`, якщо документа ще немає (новий користувач).
  Future<UserProfile?> getProfile(String uid);

  Future<void> saveProfile(UserProfile profile);
}

/// Реалізація на Cloud Firestore: документ `users/{uid}`.
class FirestoreUserProfileRepository implements UserProfileRepository {
  final FirebaseFirestore _db;

  FirestoreUserProfileRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<UserProfile?> getProfile(String uid) async {
    try {
      final snapshot = await _doc(uid).get();
      return snapshot.exists ? UserProfile.fromFirestore(snapshot) : null;
    } on FirebaseException {
      throw const ProfileFailure('Не вдалося завантажити профіль.');
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    try {
      // merge: true — оновити передані поля, не стираючи інших.
      await _doc(profile.uid).set({
        ...profile.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException {
      throw const ProfileFailure('Не вдалося зберегти профіль.');
    }
  }
}

/// Локальна реалізація (SharedPreferences) для тестів і демо-режиму.
class LocalUserProfileRepository implements UserProfileRepository {
  final AppPreferences _prefs;
  final _cache = <String, UserProfile>{};

  LocalUserProfileRepository(this._prefs);

  @override
  Future<UserProfile?> getProfile(String uid) async {
    final cached = _cache[uid];
    final city = _prefs.city(uid);
    if (cached == null && city.isEmpty) return null;
    return (cached ?? UserProfile(uid: uid, name: '', email: '')).copyWith(
      city: city,
    );
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    _cache[profile.uid] = profile;
    await _prefs.setCity(profile.uid, profile.city);
  }
}
