/// Whole days until [until], rounded up; 0 once it has passed.
int daysLeft(DateTime until, {DateTime? now}) {
  final left = until.difference(now ?? DateTime.now());
  if (left.isNegative) return 0;
  return (left.inMinutes / Duration.minutesPerDay).ceil();
}
