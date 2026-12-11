import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/place_card.dart';
import '../../../core/widgets/search_field.dart';
import '../../../data/places/place.dart';
import '../bloc/places_bloc.dart';
import '../widgets/delete_place_dialog.dart';
import '../widgets/filter_sheet.dart';

/// M5 · Список закладів із пошуком і фільтрами (FR-07, FR-11).
///
/// CustomScrollView поєднує в одному прокручуванні заголовок, поле пошуку,
/// чипи категорій (SliverToBoxAdapter) та лінивий список карток
/// (SliverList.separated): картки будуються лише тоді, коли видимі.
class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  late final _search = TextEditingController(
    text: context.read<PlacesBloc>().state.filter.query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(Place place) async {
    final bloc = context.read<PlacesBloc>();
    if (await DeletePlaceDialog.show(context, place)) {
      bloc.add(PlaceDeleteRequested(place));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: BlocBuilder<PlacesBloc, PlacesState>(
        builder: (context, state) {
          final places = state.visible;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Заклади', style: AppText.title),
                          ),
                          if (!state.isLoading)
                            Text(
                              '${state.places.length}',
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SearchField(
                              hint: 'Пошук за назвою',
                              controller: _search,
                              onChanged: (q) => context.read<PlacesBloc>().add(
                                PlacesSearchChanged(q),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _FilterButton(
                            active: state.filter.minRating > 0,
                            onTap: () => FilterSheet.show(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _CategoryChips(selected: state.filter.category),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              if (state.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (places.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(filtered: state.filter.narrowsList),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                  sliver: SliverList.separated(
                    itemCount: places.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final place = places[index];
                      return PlaceCard(
                        key: ValueKey(place.id),
                        place: place,
                        onTap: () => AppRoutes.openPlace(context, place.id),
                        onLongPress: () => _confirmDelete(place),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Горизонтальний ряд чипів «Усі», «Кав’ярні», «Ресторани»…
class _CategoryChips extends StatelessWidget {
  final PlaceCategory? selected;

  const _CategoryChips({required this.selected});

  @override
  Widget build(BuildContext context) {
    final options = <PlaceCategory?>[null, ...PlaceCategory.values];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = options[index];
          final isSelected = category == selected;
          return Material(
            color: isSelected ? AppColors.primary : AppColors.surface,
            shape: StadiumBorder(
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.read<PlacesBloc>().add(
                PlacesCategoryChanged(category),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    category?.plural ?? 'Усі',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;

  const _FilterButton({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: active ? AppColors.accent : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(
            Icons.tune,
            size: 22,
            color: active ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool filtered;

  const _EmptyState({required this.filtered});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 96),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            filtered ? Icons.search_off : Icons.place_outlined,
            size: 48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            filtered ? 'Нічого не знайдено' : 'Ще немає закладів',
            style: AppText.section,
          ),
          const SizedBox(height: 6),
          Text(
            filtered
                ? 'Змініть запит або фільтри.'
                : 'Натисніть «+», щоб додати перший заклад.',
            textAlign: TextAlign.center,
            style: AppText.body,
          ),
        ],
      ),
    );
  }
}
