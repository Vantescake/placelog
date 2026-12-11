import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:placelog/data/auth/auth_repository.dart';
import 'package:placelog/data/places/demo_places.dart';
import 'package:placelog/data/places/local_places_repository.dart';
import 'package:placelog/data/places/place.dart';
import 'package:placelog/features/main/main_shell.dart';
import 'package:placelog/features/places/bloc/places_bloc.dart';
import 'package:placelog/features/profile/bloc/settings_cubit.dart';

import 'fake_auth_repository.dart';
import 'fake_storage_repository.dart';
import 'test_app.dart';

Place _place(String name, PlaceCategory category, int rating, int day) => Place(
  id: name,
  name: name,
  address: 'вул. Тестова, 1, Львів',
  category: category,
  visitDate: DateTime(2026, 9, day),
  rating: rating,
);

void main() {
  group('LocalPlacesRepository (SharedPreferences)', () {
    test(
      'перший запуск — демо-дані, зміни зберігаються між запусками',
      () async {
        final prefs = await memoryPreferences();
        final repo = LocalPlacesRepository(prefs, latency: Duration.zero);

        expect(
          await repo.watchPlaces('u1').first,
          hasLength(DemoPlaces.all.length),
        );

        final created = await repo.addPlace(
          'u1',
          _place('Нова кав’ярня', PlaceCategory.cafe, 5, 20).copyWith(id: ''),
        );
        expect(created.id, isNotEmpty);
        await repo.deletePlace('u1', 'demo-1');

        // «Перезапуск»: новий репозиторій над тим самим сховищем.
        final restarted = LocalPlacesRepository(prefs, latency: Duration.zero);
        final places = await restarted.watchPlaces('u1').first;
        expect(places.first.name, 'Нова кав’ярня');
        expect(places.any((p) => p.id == 'demo-1'), isFalse);

        // Дані іншого користувача окремі.
        expect(
          await restarted.watchPlaces('u2').first,
          hasLength(DemoPlaces.all.length),
        );
      },
    );

    test('Place: toJson / fromJson', () {
      final place = DemoPlaces.all.first;
      final copy = Place.fromJson(place.toJson());
      expect(copy.name, place.name);
      expect(copy.category, place.category);
      expect(copy.visitDate, place.visitDate);
      expect(copy.photos.map((p) => p.url), place.photos.map((p) => p.url));
      expect(copy.city, 'Львів');
    });
  });

  group('PlacesFilter', () {
    final places = [
      _place('Бар «Ніч»', PlaceCategory.bar, 3, 1),
      _place('Кав’ярня «Ранок»', PlaceCategory.cafe, 5, 2),
      _place('Кав’ярня «Вечір»', PlaceCategory.cafe, 2, 3),
    ];

    test('пошук без урахування регістру', () {
      final result = const PlacesFilter(query: 'КАВ').apply(places);
      expect(result.map((p) => p.name), [
        'Кав’ярня «Вечір»',
        'Кав’ярня «Ранок»',
      ]);
    });

    test('категорія та мінімальна оцінка', () {
      final result = const PlacesFilter(
        category: PlaceCategory.cafe,
        minRating: 4,
      ).apply(places);
      expect(result.single.name, 'Кав’ярня «Ранок»');
    });

    test('сортування', () {
      String first(PlacesSort sort) =>
          PlacesFilter(sort: sort).apply(places).first.name;
      expect(first(PlacesSort.visitDate), 'Кав’ярня «Вечір»');
      expect(first(PlacesSort.rating), 'Кав’ярня «Ранок»');
      expect(first(PlacesSort.name), 'Бар «Ніч»');
    });
  });

  group('PlacesBloc', () {
    test('завантаження, сортування зберігається, видалення', () async {
      final prefs = await memoryPreferences();
      final bloc = PlacesBloc(
        LocalPlacesRepository(prefs, latency: Duration.zero),
        FakeStorageRepository(),
        prefs,
      );
      addTearDown(bloc.close);

      bloc.add(const PlacesSubscriptionRequested('u1'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<PlacesState>().having(
            (s) => s.status,
            'status',
            PlacesStatus.success,
          ),
        ),
      );
      expect(bloc.state.places, hasLength(DemoPlaces.all.length));

      bloc.add(const PlacesSortChanged(PlacesSort.name));
      await bloc.stream.first;
      expect(prefs.placesSort, 'name');
      // Новий BLoC (наступний запуск) відновлює сортування.
      final next = PlacesBloc(
        LocalPlacesRepository(prefs, latency: Duration.zero),
        FakeStorageRepository(),
        prefs,
      );
      expect(next.state.filter.sort, PlacesSort.name);
      await next.close();

      final victim = bloc.state.places.first;
      bloc.add(PlaceDeleteRequested(victim));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<PlacesState>().having(
            (s) => s.places.length,
            'length',
            DemoPlaces.all.length - 1,
          ),
        ),
      );
    });
  });

  test('SettingsCubit зберігає мову', () async {
    final prefs = await memoryPreferences();
    final cubit = SettingsCubit(prefs);
    expect(cubit.state, AppLanguage.uk);
    await cubit.setLanguage(AppLanguage.en);
    expect(SettingsCubit(prefs).state, AppLanguage.en);
  });

  testWidgets('створення закладу через форму', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await memoryPreferences();

    await tester.pumpWidget(
      testApp(
        const MainShell(),
        auth: FakeAuthRepository(
          signedIn: const AppUser(uid: 'u1', email: 'a@b.c', name: 'Андрій'),
        ),
        prefs: prefs,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('${DemoPlaces.all.length}'), findsOneWidget);

    await tester.tap(find.byTooltip('Додати заклад'));
    await tester.pumpAndSettle();
    expect(find.text('Новий заклад'), findsOneWidget);

    // Порожня форма не зберігається.
    await tester.ensureVisible(find.text('Зберегти заклад'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Зберегти заклад'));
    await tester.pump();
    expect(find.text('Поставте оцінку від 1 до 5.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Кав’ярня «Тест»');
    await tester.enterText(fields.at(1), 'вул. Тестова, 1, Львів');
    await tester.ensureVisible(find.bySemanticsLabel('Оцінка 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Оцінка 4'));
    await tester.ensureVisible(find.text('Зберегти заклад'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Зберегти заклад'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Вкажіть'), findsNothing);
    expect(find.text('Поставте оцінку від 1 до 5.'), findsNothing);
    expect(find.text('Новий заклад'), findsNothing);
    expect(find.text('${DemoPlaces.all.length + 1}'), findsOneWidget);
    expect(prefs.placesJson('u1'), contains('Кав’ярня «Тест»'));
  });
}
