part of 'create_place_bloc.dart';

sealed class CreatePlaceState {
  const CreatePlaceState();
}

/// Форма відкрита, запит ще не надсилався.
final class CreatePlaceInitialState extends CreatePlaceState {
  const CreatePlaceInitialState();
}

final class PlaceCreatingState extends CreatePlaceState {
  const PlaceCreatingState();
}

final class PlaceCreateSuccessState extends CreatePlaceState {
  /// Створений заклад з id, присвоєним Firestore.
  final Place place;

  const PlaceCreateSuccessState(this.place);
}

final class PlaceCreateErrorState extends CreatePlaceState {
  final String message;

  const PlaceCreateErrorState(this.message);
}
