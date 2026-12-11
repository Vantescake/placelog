/// Форматування дат, оцінок і чисел для інтерфейсу.
abstract final class Formatters {
  /// 12.09.2026
  static String date(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}.${two(date.month)}.${date.year}';
  }

  /// 4.333 → «4,3» (десяткова кома, як прийнято в українській).
  static String rating(num value) =>
      value.toStringAsFixed(1).replaceAll('.', ',');

  /// Українська множина: 1 заклад, 2 заклади, 5 закладів.
  static String plural(int n, String one, String few, String many) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }

  static String places(int n) => plural(n, 'заклад', 'заклади', 'закладів');
}
