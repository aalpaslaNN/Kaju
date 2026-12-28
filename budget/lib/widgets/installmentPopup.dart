import 'package:budget/database/tables.dart';
import 'package:budget/functions.dart';
import 'package:budget/pages/addTransactionPage.dart';
import 'package:budget/struct/databaseGlobal.dart';
import 'package:budget/struct/installments.dart';
import 'package:budget/struct/numberInput.dart';
import 'package:budget/widgets/framework/popupFramework.dart';
import 'package:flutter/material.dart';

class InstallmentPopup extends StatefulWidget {
  const InstallmentPopup({required this.wallet, super.key});
  final TransactionWallet wallet;
  @override
  State<InstallmentPopup> createState() => _InstallmentPopupState();
}

class _InstallmentPopupState extends State<InstallmentPopup> {
  final name = TextEditingController();
  final amount = TextEditingController();
  final count = TextEditingController(text: "3");
  DateTime first = DateTime.now();
  bool saving = false;

  Future<void> save() async {
    double? total = parseTypedNumber(amount.text);
    int? n = int.tryParse(count.text.trim());
    if (saving || total == null || total <= 0 || n == null || n < 2 || n > 60) {
      return;
    }
    final picked = await selectCategorySequence(
      context,
      selectedCategory: null,
      setSelectedCategory: (_) {},
      selectedSubCategory: null,
      setSelectedSubCategory: (_) {},
      selectedIncomeInitial: false,
      allowReorder: false,
    );
    final category = picked.main;
    if (category == null || !mounted) return;
    setState(() => saving = true);
    final amounts = splitInstallments(total, n);
    for (int i = 0; i < n; i++) {
      final date = installmentDate(first, i);
      final paid = !date.isAfter(DateTime.now());
      await database.createOrUpdateTransaction(
        insert: true,
        Transaction(
          transactionPk: "-1",
          name: "${name.text.trim()} (${i + 1}/$n)",
          amount: -amounts[i],
          note: "",
          categoryFk: category.categoryPk,
          subCategoryFk: picked.sub?.categoryPk,
          walletFk: widget.wallet.walletPk,
          dateCreated: date,
          income: false,
          paid: paid,
          skipPaid: false,
          type: paid ? null : TransactionSpecialType.upcoming,
        ),
      );
    }
    if (mounted) popRoute(context);
  }

  Widget field(TextEditingController c, String label, TextInputType type) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          keyboardType: type,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return PopupFramework(
      title: "Taksitli harcama",
      child: Column(children: [
        field(name, "Açıklama", TextInputType.text),
        field(amount, "Toplam tutar",
            const TextInputType.numberWithOptions(decimal: true)),
        field(count, "Taksit sayısı (2-60)", TextInputType.number),
        OutlinedButton(
          onPressed: () async {
            final d = await showDatePicker(
                context: context,
                initialDate: first,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100));
            if (d != null) setState(() => first = d);
          },
          child: Text("İlk taksit: ${first.day}.${first.month}.${first.year}"),
        ),
        const SizedBox(height: 10),
        FilledButton(
            onPressed: saving ? null : save,
            child: const Text("Kategori seç ve kaydet")),
      ]),
    );
  }
}
