import 'package:flutter/material.dart';

import '../../data/places/place.dart';

/// Фото закладу за посиланням із градієнтом категорії як заглушкою
/// (поки фото вантажиться, якщо його немає або воно не завантажилось).
///
/// Розмір задає батьківський віджет.
class PlaceImage extends StatelessWidget {
  final String? url;
  final PlaceCategory category;
  final BorderRadius borderRadius;

  const PlaceImage({
    super.key,
    required this.url,
    required this.category,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: category.gradient,
        ),
      ),
      child: const SizedBox.expand(),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: url == null
          ? placeholder
          : Image.network(
              url!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              // У вебі дозволяє показати зображення з іншого домену без CORS.
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (_, _, _) => placeholder,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
            ),
    );
  }
}
