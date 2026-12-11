import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/app_services.dart';
import '../../../data/media/media_storage_repository.dart';
import '../../../data/places/place.dart';
import '../../../data/places/places_repository.dart';

part 'update_place_event.dart';
part 'update_place_state.dart';

/// Редагування наявного закладу (FR-07, FR-08, FR-09).
///
/// Подія [UpdatePlaceEvent] → стани [PlaceUpdatingState] →
/// [PlaceUpdateSuccessState] або [PlaceUpdateErrorState].
/// Після оновлення документа видаляє зі сховища фото, які користувач
/// прибрав у формі, щоб у bucket-і не лишалось «осиротілих» файлів.
class UpdatePlaceBloc extends Bloc<UpdatePlaceEvent, UpdatePlaceState> {
  final PlacesRepository _repository;
  final MediaStorageRepository _storage;
  final String userId;

  UpdatePlaceBloc(this._repository, this._storage, {required this.userId})
    : super(const UpdatePlaceInitialState()) {
    on<UpdatePlaceEvent>(_onUpdate);
  }

  Future<void> _onUpdate(
    UpdatePlaceEvent event,
    Emitter<UpdatePlaceState> emit,
  ) async {
    if (state is PlaceUpdatingState) return;

    emit(const PlaceUpdatingState());
    try {
      await _repository.updatePlace(userId, event.updated);

      final kept = {for (final p in event.updated.photos) p.path};
      for (final photo in event.original.photos) {
        if (photo.isStored && !kept.contains(photo.path)) {
          await _storage.delete(photo.path).catchError((_) {});
        }
      }

      await AppServices.analytics.logEvent('place_updated', {
        'category': event.updated.category.name,
        'rating': event.updated.rating,
      });
      emit(PlaceUpdateSuccessState(event.updated));
    } on PlacesFailure catch (e) {
      emit(PlaceUpdateErrorState(e.message));
    }
  }
}
