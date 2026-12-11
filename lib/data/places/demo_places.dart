import 'place.dart';

/// Демонстраційні дані для тестів і демо-режиму без мережі.
abstract final class DemoPlaces {
  static PlacePhoto _photo(int id) =>
      PlacePhoto(url: 'https://picsum.photos/id/$id/600/400');

  static final List<Place> all = List.unmodifiable([
    Place(
      id: 'demo-1',
      name: 'Кав’ярня «Black Honey»',
      address: 'вул. Руська, 12, Львів',
      category: PlaceCategory.cafe,
      visitDate: DateTime(2026, 9, 12),
      rating: 5,
      notes:
          'Чудова кава, тихо зранку. Треба спробувати ще раз сирник. '
          'Можна працювати під час відключень.',
      photos: [_photo(431), _photo(1060), _photo(225), _photo(30)],
    ),
    Place(
      id: 'demo-2',
      name: 'Піцерія «La П’єц»',
      address: 'вул. Шевська, 8, Львів',
      category: PlaceCategory.pizzeria,
      visitDate: DateTime(2026, 9, 5),
      rating: 4,
      notes: 'Тонке тісто, принесли за 15 хвилин. Наступного разу — «Чотири сири».',
      photos: [_photo(292), _photo(488)],
    ),
    Place(
      id: 'demo-3',
      name: 'Бар «Братиська»',
      address: 'вул. Вірменська, 20, Львів',
      category: PlaceCategory.bar,
      visitDate: DateTime(2026, 8, 29),
      rating: 3,
      notes: 'Ввечері гучно, але добрі настоянки й закуски.',
      photos: [_photo(766)],
    ),
    Place(
      id: 'demo-4',
      name: 'Суші-бар «Осама Суші»',
      address: 'просп. Свободи, 15, Львів',
      category: PlaceCategory.sushi,
      visitDate: DateTime(2026, 8, 20),
      rating: 4,
      notes: 'Свіжа риба, великі порції. Філадельфія — найкраща.',
      photos: [_photo(835), _photo(312)],
    ),
    Place(
      id: 'demo-5',
      name: 'Ресторан «Кришталь»',
      address: 'вул. Личаківська, 40, Львів',
      category: PlaceCategory.restaurant,
      visitDate: DateTime(2026, 8, 14),
      rating: 5,
      notes: 'Святкова вечеря. Качка з яблуками й уважний офіціант.',
      photos: [_photo(42), _photo(63), _photo(425)],
    ),
    Place(
      id: 'demo-6',
      name: 'Кав’ярня «Зерно»',
      address: 'вул. Городоцька, 7, Львів',
      category: PlaceCategory.cafe,
      visitDate: DateTime(2026, 8, 2),
      rating: 4,
      notes: 'Смачний флет-вайт, мало місць.',
    ),
    Place(
      id: 'demo-7',
      name: 'Ресторан «Дача»',
      address: 'вул. Зелена, 102, Львів',
      category: PlaceCategory.restaurant,
      visitDate: DateTime(2026, 7, 25),
      rating: 3,
      notes: 'Гарна тераса, але довго чекали замовлення.',
      photos: [_photo(488)],
    ),
    Place(
      id: 'demo-8',
      name: 'Кав’ярня «Ранок»',
      address: 'вул. Хрещатик, 22, Київ',
      category: PlaceCategory.cafe,
      visitDate: DateTime(2026, 7, 18),
      rating: 2,
      notes: 'Кава гірка, круасан черствий.',
    ),
  ]);
}
