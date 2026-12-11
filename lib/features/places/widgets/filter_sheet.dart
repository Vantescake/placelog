import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../bloc/places_bloc.dart';

/// Панель сортування та фільтра за мінімальною оцінкою (FR-11).
///
/// Зміни одразу надсилаються в [PlacesBloc], тож список під панеллю
/// оновлюється наживо.
class FilterSheet extends StatelessWidget {
  const FilterSheet({super.key});

  /// PlacesBloc надано вище за MaterialApp, тому він доступний і в
  /// маршруті нижньої панелі.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const FilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<PlacesBloc, PlacesState>(
        buildWhen: (a, b) => a.filter != b.filter,
        builder: (context, state) {
          final filter = state.filter;
          final bloc = context.read<PlacesBloc>();

          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            children: [
              const Text('Сортування', style: AppText.section),
              const SizedBox(height: 8),
              for (final sort in PlacesSort.values)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(sort.label, style: AppText.input),
                  trailing: sort == filter.sort
                      ? const Icon(Icons.check, color: AppColors.accent)
                      : null,
                  onTap: () => bloc.add(PlacesSortChanged(sort)),
                ),
              const SizedBox(height: 12),
              const Text('Мінімальна оцінка', style: AppText.section),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final rating in [0, 2, 3, 4, 5])
                    ChoiceChip(
                      label: Text(rating == 0 ? 'Будь-яка' : '$rating★ і вище'),
                      selected: filter.minRating == rating,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: const TextStyle(color: AppColors.textPrimary),
                      onSelected: (_) =>
                          bloc.add(PlacesMinRatingChanged(rating)),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
