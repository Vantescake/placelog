import 'dart:async';
import 'dart:convert';

import '../storage/app_preferences.dart';
import 'demo_places.dart';
import 'place.dart';
import 'places_repository.dart';

/// Локальна реалізація [PlacesRepository]: JSON у SharedPreferences.
///
/// З ЛР6 основне сховище — Cloud Firestore ([FirestorePlacesRepository]),
/// а ця реалізація лишилась для тестів і демо-режиму без мережі. Під час
/// першого входу список заповнюється закладами з [DemoPlaces].
class LocalPlacesRepository implements PlacesRepository {
  final AppPreferences _prefs;
  final Duration latency;

  /// Сповіщає підписників [watchPlaces] про зміни: (uid, новий список).
  final _changes = StreamController<(String, List<Place>)>.broadcast();

  LocalPlacesRepository(
    this._prefs, {
    this.latency = const Duration(milliseconds: 600),
  });

  @override
  Stream<List<Place>> watchPlaces(String userId) async* {
    await Future<void>.delayed(latency);
    yield _read(userId);
    yield* _changes.stream
        .where((change) => change.$1 == userId)
        .map((change) => change.$2);
  }

  @override
  Future<Place> addPlace(String userId, Place place) async {
    await Future<void>.delayed(latency);
    final saved = place.copyWith(id: _newId());
    await _write(userId, [saved, ..._read(userId)]);
    return saved;
  }

  @override
  Future<void> updatePlace(String userId, Place place) async {
    await Future<void>.delayed(latency);
    final places = [..._read(userId)];
    final index = places.indexWhere((p) => p.id == place.id);
    if (index == -1) {
      throw const PlacesFailure('Заклад не знайдено: можливо, його видалено.');
    }
    places[index] = place;
    await _write(userId, places);
  }

  @override
  Future<void> deletePlace(String userId, String placeId) async {
    await Future<void>.delayed(latency);
    final places = _read(userId).where((p) => p.id != placeId).toList();
    await _write(userId, places);
  }

  List<Place> _read(String userId) {
    final json = _prefs.placesJson(userId);
    if (json == null) return DemoPlaces.all;
    try {
      final list = jsonDecode(json) as List;
      return List.unmodifiable(
        list.map((e) => Place.fromJson(e as Map<String, Object?>)),
      );
    } on Object {
      throw const PlacesFailure('Не вдалося прочитати збережені заклади.');
    }
  }

  Future<void> _write(String userId, List<Place> places) async {
    final json = jsonEncode([for (final p in places) p.toJson()]);
    await _prefs.setPlacesJson(userId, json);
    _changes.add((userId, List.unmodifiable(places)));
  }

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
