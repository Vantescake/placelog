import 'package:cloud_firestore/cloud_firestore.dart';

import 'place.dart';
import 'places_repository.dart';

/// Реалізація [PlacesRepository] на Cloud Firestore.
///
/// Структура даних: `users/{uid}/places/{placeId}` — кожен користувач має
/// власну підколекцію закладів, а правила безпеки дозволяють доступ
/// лише власнику (`request.auth.uid == uid`).
class FirestorePlacesRepository implements PlacesRepository {
  final FirebaseFirestore _db;

  FirestorePlacesRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _places(String userId) =>
      _db.collection('users').doc(userId).collection('places');

  @override
  Stream<List<Place>> watchPlaces(String userId) {
    // snapshots() — потік: Firestore надсилає новий знімок після кожної
    // зміни на сервері або в локальному кеші (офлайн-режим).
    return _places(userId)
        .orderBy('visitDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Place.fromFirestore).toList())
        .handleError(
          (Object e) => throw _failure(e, 'Не вдалося завантажити заклади.'),
        );
  }

  @override
  Future<Place> addPlace(String userId, Place place) async {
    // doc() без аргументу генерує id заздалегідь, тож його можна повернути.
    final ref = _places(userId).doc();
    try {
      await ref.set({
        ...place.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return place.copyWith(id: ref.id);
    } on FirebaseException catch (e) {
      throw _failure(e, 'Не вдалося зберегти заклад.');
    }
  }

  @override
  Future<void> updatePlace(String userId, Place place) async {
    try {
      await _places(userId).doc(place.id).update({
        ...place.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _failure(e, 'Не вдалося оновити заклад.');
    }
  }

  @override
  Future<void> deletePlace(String userId, String placeId) async {
    try {
      await _places(userId).doc(placeId).delete();
    } on FirebaseException catch (e) {
      throw _failure(e, 'Не вдалося видалити заклад.');
    }
  }

  /// Перетворює помилку Firestore на зрозуміле повідомлення.
  static PlacesFailure _failure(Object error, String fallback) {
    final code = error is FirebaseException ? error.code : '';
    return PlacesFailure(switch (code) {
      'permission-denied' => 'Немає доступу до цих даних. Увійдіть знову.',
      'unavailable' => 'Немає з’єднання з сервером. Зміни збережуться пізніше.',
      'not-found' => 'Заклад не знайдено: можливо, його видалено.',
      _ => fallback,
    });
  }
}
