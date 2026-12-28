// Amounts in cents so nothing is lost; the last installment takes the rest
List<double> splitInstallments(double total, int count) {
  int cents = (total * 100).round();
  int each = cents ~/ count;
  return [
    for (int i = 0; i < count; i++)
      (i == count - 1 ? cents - each * (count - 1) : each) / 100
  ];
}

// The 31st falls on the last day of shorter months, without drifting
DateTime installmentDate(DateTime first, int index) {
  int last = DateTime(first.year, first.month + index + 1, 0).day;
  return DateTime(first.year, first.month + index,
      first.day > last ? last : first.day, 12);
}
