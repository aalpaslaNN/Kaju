import 'package:budget/struct/installments.dart';
import 'package:budget/struct/numberInput.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
