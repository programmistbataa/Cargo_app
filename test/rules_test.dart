import 'package:cargo_app/core/permissions.dart';
import 'package:cargo_app/core/rules.dart';
import 'package:cargo_app/core/validators.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('үнэ жингээр бодогдоно', () {
    expect(calculatePrice(2.5, tariff: 2500), 6250);
    expect(calculatePrice(1.234, tariff: 2500), 3085);
  });
  test('доод үнэ 3000', () {
    expect(calculatePrice(0.5, tariff: 2500), 3000);
  });
  test('төлөв алгасахгүй, буцахгүй', () {
    expect(canMove(ParcelStatus.registered, ParcelStatus.inTransit), false);
    expect(canMove(ParcelStatus.inWarehouse, ParcelStatus.registered), false);
  });
  test('жингүй ачаа тээвэрт гарахгүй', () {
    const from = ParcelStatus.inWarehouse, to = ParcelStatus.inTransit;
    expect(canMove(from, to), false);
    expect(canMove(from, to, weight: 1), true);
  });
  test('утас', () {
    expect(validatePhone('99112233'), null);
    expect(validatePhone('12345678'), isNotNull);
  });
  test('трак код', () {
    expect(validateTrack('mn827394'), null);
    expect(validateTrack('TRACK-MN827394'), isNotNull);
  });
  test('жин, нууц үг', () {
    expect(validateWeight('1001'), isNotNull);
    expect(validateWeight('0'), isNotNull);
    expect(validatePassword('12345'), isNotNull);
  });
  test('зөвхөн эзэн нь засна', () {
    const owner = AppUser(
        id: 1, name: 'А', phone: '99112233', role: UserRole.customer);
    const mine = Parcel(ownerId: 1, trackCode: 'AB123456', description: 'x');
    const other = Parcel(ownerId: 2, trackCode: 'AB123457', description: 'x');
    expect(canEditParcel(owner, mine), true);
    expect(canEditParcel(owner, other), false);
  });
}
