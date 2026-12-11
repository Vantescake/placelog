import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:placelog/data/media/media_storage_repository.dart';
import 'package:placelog/data/media/supabase_storage_repository.dart';
import 'package:placelog/data/places/local_places_repository.dart';
import 'package:placelog/data/places/place.dart';
import 'package:placelog/features/places/bloc/create_place_bloc.dart';
import 'package:placelog/features/places/bloc/photo_upload_bloc.dart';
import 'package:placelog/features/places/bloc/update_place_bloc.dart';

import 'fake_storage_repository.dart';
import 'test_app.dart';

PickedImage _image({int size = 1024, String type = 'image/jpeg'}) =>
    PickedImage(
      bytes: Uint8List(size),
      fileName: 'photo.jpg',
      contentType: type,
    );

Place _place({List<PlacePhoto> photos = const []}) => Place(
  name: 'Кав’ярня «Тест»',
  address: 'вул. Тестова, 1, Львів',
  category: PlaceCategory.cafe,
  visitDate: DateTime(2026, 11, 1),
  rating: 5,
  photos: photos,
);

void main() {
  group('SupabaseStorageRepository (REST API, http)', () {
    test('upload: POST з apikey і повертає публічне посилання', () async {
      late http.Request sent;
      final repo = SupabaseStorageRepository(
        baseUrl: 'https://demo.supabase.co',
        anonKey: 'anon-key',
        bucket: 'place-photos',
        client: MockClient((request) async {
          sent = request;
          return http.Response(jsonEncode({'Key': 'place-photos/x.jpg'}), 200);
        }),
      );

      final file = await repo.upload(path: 'users/u1/x.jpg', file: _image());

      expect(sent.method, 'POST');
      expect(
        sent.url.toString(),
        'https://demo.supabase.co/storage/v1/object/place-photos/users/u1/x.jpg',
      );
      expect(sent.headers['apikey'], 'anon-key');
      expect(sent.headers['Authorization'], 'Bearer anon-key');
      expect(sent.headers['Content-Type'], 'image/jpeg');
      expect(
        file.url,
        'https://demo.supabase.co/storage/v1/object/public/place-photos/users/u1/x.jpg',
      );
    });

    test('помилка доступу перетворюється на StorageFailure', () async {
      final repo = SupabaseStorageRepository(
        baseUrl: 'https://demo.supabase.co',
        anonKey: 'k',
        client: MockClient(
          (_) async => http.Response('{"message":"new row violates"}', 403),
        ),
      );
      expect(
        () => repo.upload(path: 'users/u1/x.jpg', file: _image()),
        throwsA(isA<StorageFailure>()),
      );
    });

    test('файл понад 5 МБ не надсилається', () async {
      var called = false;
      final repo = SupabaseStorageRepository(
        client: MockClient((_) async {
          called = true;
          return http.Response('', 200);
        }),
      );
      await expectLater(
        repo.upload(path: 'a.jpg', file: _image(size: 6 * 1024 * 1024)),
        throwsA(isA<StorageFailure>()),
      );
      expect(called, isFalse);
    });
  });

  group('PhotoUploadBloc', () {
    test('успішне завантаження повертає метадані фото', () async {
      final storage = FakeStorageRepository();
      final bloc = PhotoUploadBloc(storage, userId: 'u1');
      addTearDown(bloc.close);

      bloc.add(PhotoUploadRequested(_image()));
      await expectLater(
        bloc.stream,
        emitsInOrder([isA<PhotoUploading>(), isA<PhotoUploadSuccess>()]),
      );
      final photo = (bloc.state as PhotoUploadSuccess).photo;
      expect(photo.path, startsWith('users/u1/places/'));
      expect(storage.files, contains(photo.path));
    });

    test('неприпустимий тип файлу — помилка без завантаження', () async {
      final storage = FakeStorageRepository();
      final bloc = PhotoUploadBloc(storage, userId: 'u1');
      addTearDown(bloc.close);

      bloc.add(PhotoUploadRequested(_image(type: 'application/pdf')));
      await expectLater(bloc.stream, emits(isA<PhotoUploadFailure>()));
      expect(storage.files, isEmpty);
    });
  });

  group('CreatePlaceBloc / UpdatePlaceBloc', () {
    test('створення: Creating → Success з новим id', () async {
      final prefs = await memoryPreferences();
      final bloc = CreatePlaceBloc(
        LocalPlacesRepository(prefs, latency: Duration.zero),
        userId: 'u1',
      );
      addTearDown(bloc.close);

      bloc.add(CreatePlaceEvent(_place()));
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<PlaceCreatingState>(),
          isA<PlaceCreateSuccessState>().having(
            (s) => s.place.id,
            'id',
            isNotEmpty,
          ),
        ]),
      );
    });

    test('редагування видаляє зі сховища прибрані фото', () async {
      final prefs = await memoryPreferences();
      final repo = LocalPlacesRepository(prefs, latency: Duration.zero);
      final storage = FakeStorageRepository();
      final kept = await storage.upload(path: 'users/u1/a.jpg', file: _image());
      final removed = await storage.upload(
        path: 'users/u1/b.jpg',
        file: _image(),
      );
      PlacePhoto photo(StoredFile f) => PlacePhoto(url: f.url, path: f.path);

      final original = await repo.addPlace(
        'u1',
        _place(photos: [photo(kept), photo(removed)]),
      );
      final bloc = UpdatePlaceBloc(repo, storage, userId: 'u1');
      addTearDown(bloc.close);

      bloc.add(
        UpdatePlaceEvent(
          original: original,
          updated: original.copyWith(rating: 3, photos: [photo(kept)]),
        ),
      );
      await expectLater(
        bloc.stream,
        emitsInOrder([
          isA<PlaceUpdatingState>(),
          isA<PlaceUpdateSuccessState>(),
        ]),
      );
      expect(storage.files.keys, ['users/u1/a.jpg']);
      expect((await repo.watchPlaces('u1').first).first.rating, 3);
    });
  });
}
