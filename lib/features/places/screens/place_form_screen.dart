import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/image_picker_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/message_banner.dart';
import '../../../core/widgets/picker_field.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../data/media/media_storage_repository.dart';
import '../../../data/places/place.dart';
import '../../../data/places/places_repository.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/create_place_bloc.dart';
import '../bloc/photo_upload_bloc.dart';
import '../bloc/update_place_bloc.dart';

/// M7 · Форма створення / редагування закладу (FR-07, FR-08, FR-09).
///
/// Без [place] форма створює новий заклад через [CreatePlaceBloc], з ним —
/// редагує наявний через [UpdatePlaceBloc]. Фото завантажуються у хмарне
/// сховище через [PhotoUploadBloc]. Після збереження екран закривається
/// й повертає збережений заклад.
class PlaceFormScreen extends StatelessWidget {
  final Place? place;

  const PlaceFormScreen({super.key, this.place});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.user!.uid;
    final existing = place;

    return BlocProvider(
      create: (context) => PhotoUploadBloc(
        context.read<MediaStorageRepository>(),
        userId: userId,
      ),
      child: existing == null
          ? BlocProvider(
              create: (context) => CreatePlaceBloc(
                context.read<PlacesRepository>(),
                userId: userId,
              ),
              child: BlocConsumer<CreatePlaceBloc, CreatePlaceState>(
                // Одноразова дія у відповідь на стан — закрити форму.
                listener: (context, state) {
                  if (state is PlaceCreateSuccessState) {
                    Navigator.pop(context, state.place);
                  }
                },
                builder: (context, state) => _PlaceForm(
                  initial: null,
                  saving: state is PlaceCreatingState,
                  error: state is PlaceCreateErrorState ? state.message : null,
                  onSubmit: (place) => context.read<CreatePlaceBloc>().add(
                    CreatePlaceEvent(place),
                  ),
                ),
              ),
            )
          : BlocProvider(
              create: (context) => UpdatePlaceBloc(
                context.read<PlacesRepository>(),
                context.read<MediaStorageRepository>(),
                userId: userId,
              ),
              child: BlocConsumer<UpdatePlaceBloc, UpdatePlaceState>(
                listener: (context, state) {
                  if (state is PlaceUpdateSuccessState) {
                    Navigator.pop(context, state.place);
                  }
                },
                builder: (context, state) => _PlaceForm(
                  initial: existing,
                  saving: state is PlaceUpdatingState,
                  error: state is PlaceUpdateErrorState ? state.message : null,
                  onSubmit: (place) => context.read<UpdatePlaceBloc>().add(
                    UpdatePlaceEvent(original: existing, updated: place),
                  ),
                ),
              ),
            ),
    );
  }
}

class _PlaceForm extends StatefulWidget {
  final Place? initial;
  final bool saving;
  final String? error;
  final ValueChanged<Place> onSubmit;

  const _PlaceForm({
    required this.initial,
    required this.saving,
    required this.error,
    required this.onSubmit,
  });

  @override
  State<_PlaceForm> createState() => _PlaceFormState();
}

class _PlaceFormState extends State<_PlaceForm> {
  // Значення полів — ефемерний стан форми: до натискання «Зберегти»
  // вони потрібні лише цьому екрану.
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePickerService();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _address = TextEditingController(text: widget.initial?.address);
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late PlaceCategory _category = widget.initial?.category ?? PlaceCategory.cafe;
  late DateTime _visitDate = widget.initial?.visitDate ?? _today();
  late int _rating = widget.initial?.rating ?? 0;
  late final List<PlacePhoto> _photos = [...?widget.initial?.photos];
  bool _ratingMissing = false;

  bool get _isNew => widget.initial == null;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final category = await showOptionsSheet<PlaceCategory>(
      context,
      title: 'Категорія',
      options: PlaceCategory.values,
      labelOf: (c) => c.label,
      selected: _category,
    );
    if (category != null) setState(() => _category = category);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime(2000),
      lastDate: _today(),
      helpText: 'Дата візиту',
    );
    if (date != null) setState(() => _visitDate = date);
  }

  /// Вибір фото (image_picker) і завантаження у сховище через BLoC.
  Future<void> _addPhoto({required bool fromCamera}) async {
    final upload = context.read<PhotoUploadBloc>();
    final image = await _picker.pick(fromCamera: fromCamera);
    if (image != null) upload.add(PhotoUploadRequested(image));
  }

  void _removePhoto(PlacePhoto photo) {
    setState(() => _photos.remove(photo));
    // Фото, завантажене в цій формі, ще ніде не збережене — видаляємо файл
    // одразу. Фото, що вже були в закладі, видалить UpdatePlaceBloc після
    // збереження (якщо користувач передумає, файл лишиться).
    final wasSaved = widget.initial?.photos.contains(photo) ?? false;
    if (!wasSaved) {
      context.read<PhotoUploadBloc>().add(PhotoUploadDiscarded(photo));
    }
  }

  void _submit() {
    final valid = _formKey.currentState!.validate();
    setState(() => _ratingMissing = _rating == 0);
    if (!valid || _ratingMissing) return;

    widget.onSubmit(
      Place(
        id: widget.initial?.id ?? '',
        name: _name.text.trim(),
        address: _address.text.trim(),
        category: _category,
        visitDate: _visitDate,
        rating: _rating,
        notes: _notes.text.trim(),
        photos: List.unmodifiable(_photos),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saving = widget.saving;

    return BlocConsumer<PhotoUploadBloc, PhotoUploadState>(
      listener: (context, state) {
        if (state is PhotoUploadSuccess) {
          setState(() => _photos.add(state.photo));
        } else if (state is PhotoUploadFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      },
      builder: (context, upload) {
        final uploading = upload is PhotoUploading;
        final canAdd =
            !saving && !uploading && _photos.length < Place.maxPhotos;

        return Scaffold(
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Row(
                    children: [
                      _CloseButton(onTap: () => Navigator.maybePop(context)),
                      Expanded(
                        child: Text(
                          _isNew ? 'Новий заклад' : 'Редагування',
                          textAlign: TextAlign.center,
                          style: AppText.section,
                        ),
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Назва',
                    controller: _name,
                    hint: 'Назва закладу',
                    maxLength: 80,
                    textInputAction: TextInputAction.next,
                    enabled: !saving,
                    validator: (v) => (v ?? '').trim().length < 2
                        ? 'Вкажіть назву (щонайменше 2 символи).'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Адреса',
                    controller: _address,
                    hint: 'Вулиця, будинок, місто',
                    prefixIcon: Icons.location_on_outlined,
                    maxLength: 120,
                    textInputAction: TextInputAction.next,
                    enabled: !saving,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Вкажіть адресу.' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: PickerField(
                          label: 'Категорія',
                          value: _category.label,
                          icon: Icons.keyboard_arrow_down,
                          onTap: saving ? null : _pickCategory,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PickerField(
                          label: 'Дата візиту',
                          value: Formatters.date(_visitDate),
                          icon: Icons.calendar_today_outlined,
                          onTap: saving ? null : _pickDate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Моя оцінка', style: AppText.label),
                  const SizedBox(height: 8),
                  StarRating(
                    rating: _rating,
                    size: 36,
                    onChanged: saving
                        ? null
                        : (r) => setState(() {
                            _rating = r;
                            _ratingMissing = false;
                          }),
                  ),
                  if (_ratingMissing)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Поставте оцінку від 1 до 5.',
                        style: TextStyle(fontSize: 13, color: AppColors.accent),
                      ),
                    ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Нотатки',
                    controller: _notes,
                    hint: 'Що сподобалось, що замовити наступного разу…',
                    maxLines: 4,
                    maxLength: 1000,
                    keyboardType: TextInputType.multiline,
                    enabled: !saving,
                  ),
                  const SizedBox(height: 16),
                  _PhotosRow(
                    photos: _photos,
                    category: _category,
                    uploading: uploading,
                    onRemove: saving || uploading ? null : _removePhoto,
                    onCamera: canAdd ? () => _addPhoto(fromCamera: true) : null,
                    onGallery: canAdd
                        ? () => _addPhoto(fromCamera: false)
                        : null,
                  ),
                  const SizedBox(height: 24),
                  if (widget.error != null) ...[
                    MessageBanner.error(widget.error!),
                    const SizedBox(height: 16),
                  ],
                  AppButton(
                    text: uploading
                        ? 'Завантажується фото…'
                        : 'Зберегти заклад',
                    isLoading: saving,
                    onPressed: uploading ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PhotosRow extends StatelessWidget {
  final List<PlacePhoto> photos;
  final PlaceCategory category;
  final bool uploading;
  final ValueChanged<PlacePhoto>? onRemove;
  final VoidCallback? onCamera;
  final VoidCallback? onGallery;

  const _PhotosRow({
    required this.photos,
    required this.category,
    required this.uploading,
    required this.onRemove,
    required this.onCamera,
    required this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Фото (${photos.length}/${Place.maxPhotos}) · JPEG/PNG до 5 МБ',
          style: AppText.label,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 82,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final photo in photos)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: SizedBox.square(
                    dimension: 82,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PlaceImage(
                          url: photo.url,
                          category: category,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        if (onRemove != null)
                          Align(
                            alignment: Alignment.topRight,
                            child: GestureDetector(
                              onTap: () => onRemove!(photo),
                              child: Container(
                                margin: const EdgeInsets.all(4),
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              if (uploading)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              _AddTile(
                icon: Icons.photo_camera_outlined,
                label: 'Камера',
                onTap: onCamera,
              ),
              const SizedBox(width: 10),
              _AddTile(
                icon: Icons.image_outlined,
                label: 'Галерея',
                onTap: onGallery,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _AddTile({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AppColors.border : AppColors.accent;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 82,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 12, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const SizedBox.square(
          dimension: 42,
          child: Icon(Icons.close, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
