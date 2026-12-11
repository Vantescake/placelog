-- Налаштування Supabase Storage для PlaceLog (SQL Editor у панелі Supabase).
--
-- Bucket place-photos: публічний (фото можна відкрити за URL без входу),
-- лише зображення до 5 МБ. Користувачі PlaceLog автентифікуються через
-- Firebase Auth, а не Supabase Auth, тому запити до сховища йдуть з роллю
-- anon. Для навчального проєкту політики дозволяють anon завантажувати й
-- видаляти файли, але тільки в цьому bucket-і і тільки в папці users/.
-- У продакшні запис слід перевести на автентифікований сервер або
-- Supabase Auth із політиками за auth.uid().

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'place-photos',
  'place-photos',
  true,
  5242880,                                        -- 5 МБ (FR-09)
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Читання метаданих об'єктів (потрібне також для видалення через API).
create policy "placelog_select_photos"
  on storage.objects for select
  to anon
  using (bucket_id = 'place-photos');

-- Завантаження нових файлів лише в users/<uid>/...
create policy "placelog_insert_photos"
  on storage.objects for insert
  to anon
  with check (
    bucket_id = 'place-photos'
    and (storage.foldername(name))[1] = 'users'
  );

-- Видалення файлів (фото прибрали із закладу або видалили заклад).
create policy "placelog_delete_photos"
  on storage.objects for delete
  to anon
  using (
    bucket_id = 'place-photos'
    and (storage.foldername(name))[1] = 'users'
  );
