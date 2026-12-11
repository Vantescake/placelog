import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../data/places/place.dart';
import '../../places/bloc/places_bloc.dart';

/// Вкладка «Мої оцінки» (FR-08): середня оцінка, розподіл за зірками
/// та заклади, згруповані за оцінкою.
///
/// Для кожної групи — заголовок (SliverToBoxAdapter) і сітка карток
/// (SliverGrid) в одному CustomScrollView.
class RatingsScreen extends StatelessWidget {
  const RatingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: BlocBuilder<PlacesBloc, PlacesState>(
        builder: (context, state) {
          final groups = {
            for (var r = 5; r >= 1; r--)
              r: state.places.where((p) => p.rating == r).toList()
                ..sort((a, b) => b.visitDate.compareTo(a.visitDate)),
          };

          return CustomScrollView(
            slivers: [
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
                sliver: SliverToBoxAdapter(
                  child: Text('Мої оцінки', style: AppText.title),
                ),
              ),
              if (state.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (state.places.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text('Оцінок ще немає', style: AppText.body),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: _Summary(state: state, groups: groups),
                  ),
                ),
                for (final entry in groups.entries)
                  if (entry.value.isNotEmpty) ...[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          children: [
                            StarRating(rating: entry.key, size: 18),
                            const SizedBox(width: 10),
                            Text(
                              '${entry.value.length} '
                              '${Formatters.places(entry.value.length)}',
                              style: AppText.label,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 186,
                            ),
                        itemCount: entry.value.length,
                        itemBuilder: (context, index) =>
                            _RatedTile(place: entry.value[index]),
                      ),
                    ),
                  ],
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Середня оцінка та смуги розподілу 5★…1★.
class _Summary extends StatelessWidget {
  final PlacesState state;
  final Map<int, List<Place>> groups;

  const _Summary({required this.state, required this.groups});

  @override
  Widget build(BuildContext context) {
    final total = state.places.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                Formatters.rating(state.averageRating),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              StarRating(rating: state.averageRating.round(), size: 14),
              const SizedBox(height: 4),
              Text('$total ${Formatters.places(total)}', style: AppText.label),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                for (final entry in groups.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14,
                          child: Text('${entry.key}', style: AppText.label),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: total == 0
                                  ? 0
                                  : entry.value.length / total,
                              minHeight: 8,
                              color: AppColors.star,
                              backgroundColor: AppColors.track,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 18,
                          child: Text(
                            '${entry.value.length}',
                            textAlign: TextAlign.end,
                            style: AppText.label,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RatedTile extends StatelessWidget {
  final Place place;

  const _RatedTile({required this.place});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => AppRoutes.openPlace(context, place.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PlaceImage(url: place.coverUrl, category: place.category),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Formatters.date(place.visitDate),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
