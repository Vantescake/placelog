# PlaceLog

Лабораторні роботи з дисципліни «Кросплатформне програмування» (НУ «Львівська політехніка», ПЗ-32, Родінчук А. С.). Варіант 24: каталог відвіданих закладів з оцінками, нотатками й фото.

Сайт (prod): https://placelog-f78f8.web.app

## Можливості

- вхід, реєстрація, відновлення й зміна пароля (Firebase Authentication);
- заклади, оцінки й нотатки в Cloud Firestore (`users/{uid}/places`), правила доступу — `firestore.rules`;
- фото закладів і аватари в Supabase Storage через REST API (`supabase/storage_setup.sql`);
- керування станом на flutter_bloc;
- середовища dev і prod, CI/CD у GitHub Actions з розгортанням на Firebase Hosting.

## Середовища

Параметри середовища лежать у `config/.env.dev` і `config/.env.prod` і передаються під час запуску чи збирання:

```bash
flutter run -d chrome --dart-define-from-file=config/.env.dev
flutter run -d chrome --dart-define-from-file=config/.env.prod
flutter build web --release --dart-define-from-file=config/.env.prod
```

| Параметр | dev | prod |
|---|---|---|
| `APP_ENV` | development | production |
| `APP_NAME` | PlaceLog Dev | PlaceLog |
| `ENABLE_LOGGING` | true (журнал BLoC) | false |
| `ENABLE_ANALYTICS` | false | true |

У dev у куті екрана видно стрічку «DEV», а в профілі — поточне середовище.

## CI/CD

`.github/workflows/flutter_ci_cd.yml`: checkout → Flutter → `pub get` → `analyze` → `test` → `build web` → артефакт → Firebase Hosting.

- push у `main` — конфігурація prod, канал `live`;
- pull request — конфігурація dev, лише перевірка й збірка;
- ручний запуск — вибір dev (канал preview `dev`) або prod.

## Перевірка

```bash
flutter analyze
flutter test
```
