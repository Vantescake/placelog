import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../data/places/place.dart';
import '../bloc/places_bloc.dart';
import '../widgets/delete_place_dialog.dart';

/// M6 · Екран закладу: фото, оцінка, нотатки (FR-07, FR-08, FR-09).
///
/// Заклад береться з [PlacesBloc] за id через BlocSelector, тому після
/// редагування екран одразу показує нові дані.
class PlaceDetailsScreen extends StatelessWidget {
  final String placeId;

  const PlaceDetailsScreen({super.key, required this.placeId});

  Future<void> _edit(BuildContext context, Place place) async {
    final saved = await AppRoutes.editPlace(context, place);
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Зміни збережено.')));
    }
  }

  Future<void> _delete(BuildContext context, Place place) async {
    final bloc = context.read<PlacesBloc>();
    if (!await DeletePlaceDialog.show(context, place)) return;
    bloc.add(PlaceDeleteRequested(place));
    // Повідомлення «видалено» покаже BlocListener у MainShell.
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PlacesBloc, PlacesState, Place?>(
      selector: (state) => state.byId(placeId),
      builder: (context, place) {
        if (place == null) {
          return const Scaffold(
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppBackButton(),
                    SizedBox(height: 24),
                    Text('Заклад не знайдено', style: AppText.section),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.background,
                surfaceTintColor: Colors.transparent,
                automaticallyImplyLeading: false,
                leading: const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Center(child: AppBackButton()),
                ),
                leadingWidth: 60,
                actions: [
                  _CircleAction(
                    icon: Icons.edit_outlined,
                    tooltip: 'Редагувати',
                    onTap: () => _edit(context, place),
                  ),
                  const SizedBox(width: 8),
                  _CircleAction(
                    icon: Icons.delete_outline,
                    tooltip: 'Видалити',
                    onTap: () => _delete(context, place),
                  ),
                  const SizedBox(width: 12),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _PhotoPager(place: place),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                sliver: SliverList.list(
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(place.address, style: AppText.label),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Tag(text: place.category.label, highlighted: true),
                        _Tag(
                          text: 'Відвідано ${Formatters.date(place.visitDate)}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Моя оцінка', style: AppText.label),
                                const SizedBox(height: 6),
                                StarRating(rating: place.rating, size: 26),
                              ],
                            ),
                          ),
                          Text(
                            Formatters.rating(place.rating),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Мої нотатки',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              InkResponse(
                                onTap: () => _edit(context, place),
                                child: const Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            place.notes.isEmpty
                                ? 'Нотаток поки немає.'
                                : place.notes,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _PhotoStrip(
                      place: place,
                      onAdd: place.photos.length < Place.maxPhotos
                          ? () => _edit(context, place)
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Гортання фото в заголовку з лічильником «1 / 4».
///
/// Номер поточної сторінки — ефемерний стан: він потрібен лише цьому
/// віджету й не зберігається, тому достатньо StatefulWidget і setState.
class _PhotoPager extends StatefulWidget {
  final Place place;

  const _PhotoPager({required this.place});

  @override
  State<_PhotoPager> createState() => _PhotoPagerState();
}

class _PhotoPagerState extends State<_PhotoPager> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.place.photos;
    if (photos.isEmpty) {
      return PlaceImage(url: null, category: widget.place.category);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) => PlaceImage(
            url: photos[index].url,
            category: widget.place.category,
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_page.clamp(0, photos.length - 1) + 1} / ${photos.length}',
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoStrip extends StatelessWidget {
  final Place place;
  final VoidCallback? onAdd;

  const _PhotoStrip({required this.place, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final photo in place.photos)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox.square(
                dimension: 76,
                child: PlaceImage(
                  url: photo.url,
                  category: place.category,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          if (onAdd != null)
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onAdd,
                child: const SizedBox.square(
                  dimension: 76,
                  child: Icon(Icons.add, color: AppColors.textSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 42,
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final bool highlighted;

  const _Tag({required this.text, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.primary.withValues(alpha: 0.18)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted
              ? AppColors.primary.withValues(alpha: 0.6)
              : AppColors.border,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: highlighted ? AppColors.accent : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
