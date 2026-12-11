part of 'create_place_bloc.dart';

/// Користувач натиснув «Зберегти заклад» у формі нового закладу.
final class CreatePlaceEvent {
  final Place place;

  const CreatePlaceEvent(this.place);
}
