part of 'update_place_bloc.dart';

sealed class UpdatePlaceState {
  const UpdatePlaceState();
}

final class UpdatePlaceInitialState extends UpdatePlaceState {
  const UpdatePlaceInitialState();
}

final class PlaceUpdatingState extends UpdatePlaceState {
  const PlaceUpdatingState();
}

final class PlaceUpdateSuccessState extends UpdatePlaceState {
  final Place place;

  const PlaceUpdateSuccessState(this.place);
}

final class PlaceUpdateErrorState extends UpdatePlaceState {
  final String message;

  const PlaceUpdateErrorState(this.message);
}
