import 'package:budget/database/tables.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:budget/struct/installments.dart';
import 'package:budget/struct/numberInput.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('totals count due installments once and transfers cancel out', () async {
    final db = FinanceDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.into(db.wallets).insert(WalletsCompanion.insert(
        walletPk: Value("w"), name: "A", order: 0, currency: Value("try")));
    final wallet = await db.select(db.wallets).getSingle();
    final rows = installmentRows(
        name: "x",
        total: 100,
        count: 3,
        first: DateTime(2026, 12, 5),
        now: DateTime(2026, 12, 20),
        walletFk: "w",
        categoryFk: "1");
    expect(rows.map((r) => r.paid), [true, false, false]);
    final all = [
      ...rows,
      rows.first.copyWith(name: "market", amount: -100),
      rows.first.copyWith(amount: -200, categoryFk: "0"),
      rows.first.copyWith(amount: 200, categoryFk: "0", income: true),
    ];
    for (int i = 0; i < all.length; i++) {
      await db.into(db.transactions).insert(all[i].copyWith(transactionPk: "$i"));
    }
    final total = await db
        .watchTotalSpentInTimeRangeFromCategories(
          allWallets:
              AllWallets(list: [wallet], indexedByPk: {"w": wallet}),
          start: DateTime(2026, 12, 1),
          end: DateTime(2027, 3, 31),
          categoryFks: null,
          categoryFksExclude: null,
          budgetTransactionFilters: null,
          memberTransactionFilters: null,
        )
        .first;
    expect(total, closeTo(-133.33, 0.001));
  });

  test('installments keep every cent and the day', () {
    expect(splitInstallments(100, 3), [33.33, 33.33, 33.34]);
    expect(installmentDate(DateTime(2027, 1, 31), 1).day, 28);
    expect(installmentDate(DateTime(2027, 1, 31), 2).day, 31);
    expect(installmentDate(DateTime(2027, 11, 5), 3), DateTime(2028, 2, 5, 12));
  });

  test('decimal point phones', () {
    expect(parseTypedNumber("12.50"), 12.5);
    expect(parseTypedNumber("1,299"), 1299);
    expect(parseTypedNumber("1,50,000"), 150000);
    expect(parseTypedNumber("1,234.56"), 1234.56);
    expect(parseTypedNumber("12,5"), 12.5);
    expect(parseTypedNumber(" 300 "), 300);
    expect(parseTypedNumber(""), null);
    expect(parseTypedNumber("abc"), null);
  });

  test('decimal comma phones', () {
    double? parse(String text) => parseTypedNumber(text, decimalSeparator: ",");
    expect(parse("12,50"), 12.5);
    expect(parse("1.299"), 1299);
    expect(parse("1.234,56"), 1234.56);
    expect(parse("12.50"), 12.5);
    expect(parse("1.000.000"), 1000000);
    expect(parse("0,005"), 0.005);
    expect(parse("1 234,5"), 1234.5);
  });
}
