import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/place_card.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/stat_card.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../places/bloc/places_bloc.dart';

/// M4 · Головна (FR-06): привітання, статистика й нещодавно відвідані.
///
/// Ім'я бере з [AuthBloc], а статистику та список — з [PlacesBloc].
class HomeScreen extends StatelessWidget {
  /// Перейти на вкладку «Заклади» («Усі», поле пошуку).
  final VoidCallback onOpenPlaces;

  const HomeScreen({super.key, required this.onOpenPlaces});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        children: [
          // BlocSelector перебудовує лише привітання і лише тоді,
          // коли змінилось ім'я.
          BlocSelector<AuthBloc, AuthState, String>(
            selector: (state) => state.user?.name ?? '',
            builder: (context, name) => Text(
              name.isEmpty ? 'Привіт!' : 'Привіт, ${name.split(' ').first}',
              style: AppText.title,
            ),
          ),
          const SizedBox(height: 16),
          SearchField(hint: 'Пошук закладів', onTap: onOpenPlaces),
          const SizedBox(height: 16),
          BlocBuilder<PlacesBloc, PlacesState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              final count = state.places.length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          value: '$count',
                          label: Formatters.places(count),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          value: count == 0
                              ? '—'
                              : Formatters.rating(state.averageRating),
                          label: 'сер. оцінка',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          value: '${state.photosCount}',
                          label: 'фото',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Нещодавно відвідані',
                          style: AppText.section,
                        ),
                      ),
                      GestureDetector(
                        onTap: onOpenPlaces,
                        child: const Text('Усі', style: AppText.link),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state.recent.isEmpty)
                    const Text(
                      'Додайте перший заклад кнопкою «+».',
                      style: AppText.body,
                    ),
                  for (final place in state.recent) ...[
                    PlaceCard(
                      place: place,
                      onTap: () => AppRoutes.openPlace(context, place.id),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
