import 'package:cargo/db.dart';
import 'package:cargo/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('үнэ', () {
    expect(price(2.5, 2500), 6250);
    expect(price(1.234, 2500), 3085);
  });
  test('доод үнэ', () => expect(price(0.5, 2500), 3000));
  test('жингийн хязгаар', () {
    expect(validWeight(0), false);
    expect(validWeight(1000), true);
    expect(validWeight(1000.1), false);
  });
  test('төлөв алгасахгүй, буцахгүй', () {
    expect(advanceError(Status.registered, Status.transit, 1), isNotNull);
    expect(advanceError(Status.transit, Status.warehouse, 1), isNotNull);
  });
  test('жингүй бол тээвэрлэхгүй', () {
    expect(advanceError(Status.warehouse, Status.transit, null), isNotNull);
    expect(advanceError(Status.warehouse, Status.transit, 2), isNull);
  });
  test('утас', () {
    expect(phoneError('99112233'), isNull);
    expect(phoneError('12345678'), isNotNull);
  });
  test('трак код, нууц үг', () {
    expect(trackError('AB123456'), isNull);
    expect(trackError('AB-12'), isNotNull);
    expect(passwordError('12345'), isNotNull);
  });
  test('эрх', () {
    expect(redirectFor(false, '/admin'), '/user');
    expect(redirectFor(null, '/user'), '/login');
    expect(redirectFor(true, '/admin/cargo/1'), isNull);
    expect(canEdit(Status.warehouse), false);
  });
  test('hash', () {
    expect(hashPassword('secret1', 'a'), isNot('secret1'));
    expect(hashPassword('secret1', 'a'), isNot(hashPassword('secret1', 'b')));
  });
}
