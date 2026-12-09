/// Display formats for dates and counts. No intl package: English only.
abstract final class Format {
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// For example "Oct 18, 2026".
  static String date(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// For example "1,234".
  static String count(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (Match m) => ',');
}
