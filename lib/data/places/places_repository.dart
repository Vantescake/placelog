import 'place.dart';

/// Помилка роботи із закладами з повідомленням для користувача.
class PlacesFailure implements Exception {
  final String message;

  const PlacesFailure(this.message);

  @override
  String toString() => 'PlacesFailure: $message';
}

/// Доступ до закладів користувача (колекція `users/{uid}/places`).
///
/// BLoC-и працюють лише з цим інтерфейсом. Основна реалізація —
/// [FirestorePlacesRepository] (Cloud Firestore), а [LocalPlacesRepository]
/// використовується в тестах і демо-режимі без мережі.
abstract interface class PlacesRepository {
  /// Потік закладів, відсортованих за датою візиту (новіші спершу):
  /// перше значення — поточний список, далі — після кожної зміни в базі.
  Stream<List<Place>> watchPlaces(String userId);

  /// Створює заклад і повертає його з присвоєним id.
  Future<Place> addPlace(String userId, Place place);

  Future<void> updatePlace(String userId, Place place);

  Future<void> deletePlace(String userId, String placeId);
}
