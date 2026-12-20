import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/features/payments/data/payments_repository.dart';

void main() {
  test('Luhn check accepts test card numbers and rejects typos', () {
    expect(luhnValid('4242424242424242'), isTrue);
    expect(luhnValid('5555555555554444'), isTrue);
    expect(luhnValid('4242424242424241'), isFalse);
  });

  test('card brand is detected from the first digits', () {
    expect(cardBrandOf('4242424242424242'), 'visa');
    expect(cardBrandOf('5555555555554444'), 'mastercard');
    expect(cardBrandOf('2200123412341234'), 'mir');
    expect(cardBrandOf('6200000000000005'), 'unionpay');
  });
}
