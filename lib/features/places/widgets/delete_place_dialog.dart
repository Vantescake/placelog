import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/places/place.dart';

/// M10 · Підтвердження видалення закладу (FR-07).
///
/// Повертає `true`, якщо користувач натиснув «Видалити».
class DeletePlaceDialog extends StatelessWidget {
  static const danger = Color(0xFFB3261E);

  final Place place;

  const DeletePlaceDialog({super.key, required this.place});

  static Future<bool> show(BuildContext context, Place place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeletePlaceDialog(place: place),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final photos = place.photos.length;
    final what = photos == 0
        ? '«${place.name}» і нотатки'
        : '«${place.name}», нотатки та $photos фото';

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: danger.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline,
                size: 22,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Видалити заклад?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$what буде видалено без можливості відновлення.',
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _DialogButton(
                    text: 'Скасувати',
                    background: AppColors.background,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DialogButton(
                    text: 'Видалити',
                    background: danger,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  final String text;
  final Color background;
  final VoidCallback onPressed;

  const _DialogButton({
    required this.text,
    required this.background,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }
}
