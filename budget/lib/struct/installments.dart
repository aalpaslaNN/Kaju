import 'package:budget/database/tables.dart';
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

// The rows one installment purchase adds; due ones are already paid
List<Transaction> installmentRows(
    {required String name,
    required double total,
    required int count,
    required DateTime first,
    required DateTime now,
    required String walletFk,
    required String categoryFk,
    String? subCategoryFk}) {
  final amounts = splitInstallments(total, count);
  return [
    for (int i = 0; i < count; i++)
      Transaction(
        transactionPk: "-1",
        name: "$name (${i + 1}/$count)",
        amount: -amounts[i],
        note: "",
        categoryFk: categoryFk,
        subCategoryFk: subCategoryFk,
        walletFk: walletFk,
        dateCreated: installmentDate(first, i),
        income: false,
        paid: !installmentDate(first, i).isAfter(now),
        skipPaid: false,
        type: installmentDate(first, i).isAfter(now)
            ? TransactionSpecialType.upcoming
            : null,
      )
  ];
}
