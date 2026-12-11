part of 'places_bloc.dart';

enum PlacesStatus { initial, loading, success, failure }

enum PlacesSort {
  visitDate('Спершу нещодавні'),
  rating('Спершу з вищою оцінкою'),
  name('За назвою (А–Я)');

  final String label;

  const PlacesSort(this.label);
}

/// Параметри пошуку, фільтрації й сортування списку (FR-11).
final class PlacesFilter {
  final String query;
  final PlaceCategory? category;
  final int minRating;
  final PlacesSort sort;

  const PlacesFilter({
    this.query = '',
    this.category,
    this.minRating = 0,
    this.sort = PlacesSort.visitDate,
  });

  /// Чи звужено список (для порожнього стану «нічого не знайдено»).
  bool get narrowsList =>
      query.trim().isNotEmpty || category != null || minRating > 0;

  /// [category] передається функцією, щоб можна було встановити `null`.
  PlacesFilter copyWith({
    String? query,
    PlaceCategory? Function()? category,
    int? minRating,
    PlacesSort? sort,
  }) {
    return PlacesFilter(
      query: query ?? this.query,
      category: category != null ? category() : this.category,
      minRating: minRating ?? this.minRating,
      sort: sort ?? this.sort,
    );
  }

  List<Place> apply(List<Place> places) {
    final q = query.trim().toLowerCase();
    final result = places.where((p) {
      if (category != null && p.category != category) return false;
      if (p.rating < minRating) return false;
      return q.isEmpty || p.name.toLowerCase().contains(q);
    }).toList();

    result.sort(switch (sort) {
      PlacesSort.visitDate => (a, b) => b.visitDate.compareTo(a.visitDate),
      PlacesSort.rating =>
        (a, b) => b.rating != a.rating
            ? b.rating.compareTo(a.rating)
            : b.visitDate.compareTo(a.visitDate),
      PlacesSort.name => (a, b) => a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      ),
    });
    return result;
  }
}

/// Одноразове повідомлення для SnackBar (показує BlocListener).
final class PlacesNotice {
  final String text;
  final bool isError;

  const PlacesNotice(this.text) : isError = false;

  const PlacesNotice.error(this.text) : isError = true;
}

final class PlacesState {
  final PlacesStatus status;

  /// Усі заклади користувача (без фільтрів).
  final List<Place> places;
  final PlacesFilter filter;
  final PlacesNotice? notice;

  PlacesState({
    this.status = PlacesStatus.initial,
    this.places = const [],
    this.filter = const PlacesFilter(),
    this.notice,
  });

  /// Заклади після пошуку, фільтрів і сортування — для екрана «Заклади».
  late final List<Place> visible = filter.apply(places);

  /// Три останні візити — для головного екрана.
  late final List<Place> recent = ([
    ...places,
  ]..sort((a, b) => b.visitDate.compareTo(a.visitDate))).take(3).toList();

  bool get isLoading =>
      status == PlacesStatus.initial || status == PlacesStatus.loading;

  double get averageRating => places.isEmpty
      ? 0
      : places.map((p) => p.rating).reduce((a, b) => a + b) / places.length;

  int get photosCount => places.fold(0, (sum, p) => sum + p.photos.length);

  Place? byId(String id) {
    for (final place in places) {
      if (place.id == id) return place;
    }
    return null;
  }

  /// [notice] не переноситься: кожне повідомлення показується один раз.
  PlacesState copyWith({
    PlacesStatus? status,
    List<Place>? places,
    PlacesFilter? filter,
    PlacesNotice? notice,
  }) {
    return PlacesState(
      status: status ?? this.status,
      places: places ?? this.places,
      filter: filter ?? this.filter,
      notice: notice,
    );
  }
}
