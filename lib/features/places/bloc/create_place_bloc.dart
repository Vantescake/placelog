import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/app_services.dart';
import '../../../data/places/place.dart';
import '../../../data/places/places_repository.dart';

part 'create_place_event.dart';
part 'create_place_state.dart';

/// Створення нового закладу (FR-07, FR-08, FR-09).
///
/// Подія [CreatePlaceEvent] → стани [PlaceCreatingState] →
/// [PlaceCreateSuccessState] або [PlaceCreateErrorState].
/// Після запису у Firestore PlacesBloc отримає новий список з потоку
/// `snapshots()`, тому окремо оновлювати список не потрібно.
class CreatePlaceBloc extends Bloc<CreatePlaceEvent, CreatePlaceState> {
  final PlacesRepository _repository;
  final String userId;

  CreatePlaceBloc(this._repository, {required this.userId})
    : super(const CreatePlaceInitialState()) {
    on<CreatePlaceEvent>(_onCreate);
  }

  Future<void> _onCreate(
    CreatePlaceEvent event,
    Emitter<CreatePlaceState> emit,
  ) async {
    if (state is PlaceCreatingState) return;

    emit(const PlaceCreatingState());
    try {
      final created = await _repository.addPlace(userId, event.place);
      await AppServices.analytics.logEvent('place_created', {
        'category': created.category.name,
        'rating': created.rating,
        'photos': created.photos.length,
      });
      emit(PlaceCreateSuccessState(created));
    } on PlacesFailure catch (e) {
      emit(PlaceCreateErrorState(e.message));
    }
  }
}
