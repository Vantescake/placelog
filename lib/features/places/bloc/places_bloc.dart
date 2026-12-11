import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/media/media_storage_repository.dart';
import '../../../data/places/place.dart';
import '../../../data/places/places_repository.dart';
import '../../../data/storage/app_preferences.dart';

part 'places_event.dart';
part 'places_state.dart';

/// Список закладів користувача: завантаження, пошук, фільтри, сортування
/// (FR-07, FR-11) і видалення.
///
/// Підписується на [PlacesRepository.watchPlaces] (потік `snapshots()`
/// з Cloud Firestore), тож після створення чи редагування закладу в іншому
/// екрані або на іншому пристрої список оновлюється сам.
class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  final PlacesRepository _repository;
  final MediaStorageRepository _storage;
  final AppPreferences _prefs;

  StreamSubscription<List<Place>>? _subscription;
  String? _userId;

  PlacesBloc(this._repository, this._storage, this._prefs)
    : super(
        PlacesState(
          filter: PlacesFilter(
            sort:
                PlacesSort.values.asNameMap()[_prefs.placesSort] ??
                PlacesSort.visitDate,
          ),
        ),
      ) {
    on<PlacesSubscriptionRequested>(_onSubscriptionRequested);
    on<_PlacesUpdated>(_onUpdated);
    on<_PlacesFailed>(_onFailed);
    on<PlacesCleared>(_onCleared);
    on<PlacesSearchChanged>(
      (event, emit) => emit(
        state.copyWith(filter: state.filter.copyWith(query: event.query)),
      ),
    );
    on<PlacesCategoryChanged>(
      (event, emit) => emit(
        state.copyWith(
          filter: state.filter.copyWith(category: () => event.category),
        ),
      ),
    );
    on<PlacesMinRatingChanged>(
      (event, emit) => emit(
        state.copyWith(
          filter: state.filter.copyWith(minRating: event.minRating),
        ),
      ),
    );
    on<PlacesSortChanged>(_onSortChanged);
    on<PlaceDeleteRequested>(_onDeleteRequested);
  }

  Future<void> _onSubscriptionRequested(
    PlacesSubscriptionRequested event,
    Emitter<PlacesState> emit,
  ) async {
    await _subscription?.cancel();
    _userId = event.userId;
    emit(state.copyWith(status: PlacesStatus.loading, places: const []));

    _subscription = _repository
        .watchPlaces(event.userId)
        .listen(
          (places) => add(_PlacesUpdated(places)),
          onError: (Object error) => add(
            _PlacesFailed(
              error is PlacesFailure
                  ? error.message
                  : 'Не вдалося завантажити заклади.',
            ),
          ),
        );
  }

  void _onUpdated(_PlacesUpdated event, Emitter<PlacesState> emit) {
    emit(state.copyWith(status: PlacesStatus.success, places: event.places));
  }

  void _onFailed(_PlacesFailed event, Emitter<PlacesState> emit) {
    emit(
      state.copyWith(
        status: PlacesStatus.failure,
        notice: PlacesNotice.error(event.message),
      ),
    );
  }

  Future<void> _onCleared(
    PlacesCleared event,
    Emitter<PlacesState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = null;
    _userId = null;
    emit(PlacesState(filter: PlacesFilter(sort: state.filter.sort)));
  }

  Future<void> _onSortChanged(
    PlacesSortChanged event,
    Emitter<PlacesState> emit,
  ) async {
    emit(state.copyWith(filter: state.filter.copyWith(sort: event.sort)));
    // Вибране сортування зберігається між запусками.
    await _prefs.setPlacesSort(event.sort.name);
  }

  Future<void> _onDeleteRequested(
    PlaceDeleteRequested event,
    Emitter<PlacesState> emit,
  ) async {
    final userId = _userId;
    if (userId == null) return;
    try {
      await _repository.deletePlace(userId, event.place.id);
      // Файли фото у хмарному сховищі видаляємо слідом за документом.
      for (final photo in event.place.photos.where((p) => p.isStored)) {
        await _storage.delete(photo.path).catchError((_) {});
      }
      // Новий список прийде з потоку watchPlaces.
      emit(
        state.copyWith(notice: PlacesNotice('${event.place.name} видалено.')),
      );
    } on PlacesFailure catch (e) {
      emit(state.copyWith(notice: PlacesNotice.error(e.message)));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
