enum DateFilter {
  all('All time'),
  today('Today'),
  week('This week'),
  month('This month');

  final String label;
  const DateFilter(this.label);

  bool matches(DateTime t) {
    final now = DateTime.now();
    return switch (this) {
      DateFilter.all => true,
      DateFilter.today => t.year == now.year && t.month == now.month && t.day == now.day,
      DateFilter.week => now.difference(t).inDays < 7,
      DateFilter.month => t.year == now.year && t.month == now.month,
    };
  }
}
