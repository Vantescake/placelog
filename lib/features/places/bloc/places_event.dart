part of 'places_bloc.dart';

sealed class PlacesEvent {
  const PlacesEvent();
}

/// Завантажити заклади користувача й стежити за змінами.
final class PlacesSubscriptionRequested extends PlacesEvent {
  final String userId;

  const PlacesSubscriptionRequested(this.userId);
}

/// Вихід з акаунта: забути заклади попереднього користувача.
final class PlacesCleared extends PlacesEvent {
  const PlacesCleared();
}

final class PlacesSearchChanged extends PlacesEvent {
  final String query;

  const PlacesSearchChanged(this.query);
}

/// `null` — «Усі».
final class PlacesCategoryChanged extends PlacesEvent {
  final PlaceCategory? category;

  const PlacesCategoryChanged(this.category);
}

/// 0 — без обмеження за оцінкою.
final class PlacesMinRatingChanged extends PlacesEvent {
  final int minRating;

  const PlacesMinRatingChanged(this.minRating);
}

final class PlacesSortChanged extends PlacesEvent {
  final PlacesSort sort;

  const PlacesSortChanged(this.sort);
}

/// Підтверджене видалення закладу.
final class PlaceDeleteRequested extends PlacesEvent {
  final Place place;

  const PlaceDeleteRequested(this.place);
}

/// Внутрішні події: нове значення або помилка потоку репозиторію.
final class _PlacesUpdated extends PlacesEvent {
  final List<Place> places;

  const _PlacesUpdated(this.places);
}

final class _PlacesFailed extends PlacesEvent {
  final String message;

  const _PlacesFailed(this.message);
}
