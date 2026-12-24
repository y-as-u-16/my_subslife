/// 時刻を無視した、日付どうしの計算。
extension DateOnly on DateTime {
  /// その日の 0 時。
  DateTime get dateOnly => DateTime(year, month, day);

  bool isSameDate(DateTime other) => isSameMonth(other) && day == other.day;

  bool isSameMonth(DateTime other) =>
      year == other.year && month == other.month;

  /// [other] まであと何日か。過ぎていれば負になる。
  int daysUntil(DateTime other) {
    // 夏時間で 1 日が 24 時間でない日があっても、ずれないように UTC で数える。
    final from = DateTime.utc(year, month, day);
    return DateTime.utc(
      other.year,
      other.month,
      other.day,
    ).difference(from).inDays;
  }
}
