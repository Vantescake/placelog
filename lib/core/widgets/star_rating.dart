import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Оцінка закладу від 1 до 5 у вигляді зірок.
///
/// Якщо задано [onChanged], зірки можна натискати (форма закладу).
class StarRating extends StatelessWidget {
  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 14,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final star = Icon(
          Icons.star_rounded,
          size: size,
          color: i < rating
              ? AppColors.star
              : (onChanged == null ? AppColors.starEmpty : AppColors.border),
        );
        if (onChanged == null) {
          return Padding(
            padding: EdgeInsets.only(right: i < 4 ? 2 : 0),
            child: star,
          );
        }
        return Semantics(
          button: true,
          label: 'Оцінка ${i + 1}',
          child: InkResponse(
            onTap: () => onChanged!(i + 1),
            radius: size * 0.7,
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: star,
            ),
          ),
        );
      }),
    );
  }
}
