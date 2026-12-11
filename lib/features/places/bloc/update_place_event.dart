part of 'update_place_bloc.dart';

/// «Зберегти заклад» у формі редагування: заклад до і після змін.
final class UpdatePlaceEvent {
  final Place original;
  final Place updated;

  const UpdatePlaceEvent({required this.original, required this.updated});
}
