import '../models/parcel_status.dart';

/// Оюутны кодын сүүлийн цифр. ӨӨРИЙНХӨӨРӨӨ СОЛИНО.
const studentCodeLastDigit = 7;
const tariffPerKg = 2500 + 100 * studentCodeLastDigit;
const minPrice = 3000;

/// Жин x тариф, бүхэл төгрөг, доод тал нь 3000.
int calculatePrice(double weight, {int tariff = tariffPerKg}) {
  final price = (weight * tariff).round();
  return price < minPrice ? minPrice : price;
}

/// Зөвхөн нэг алхам урагш. Жингүй ачаа тээвэрт гарахгүй.
bool canMove(ParcelStatus from, ParcelStatus to, {double? weight}) {
  if (to != from.next) return false;
  if (to == ParcelStatus.inTransit && weight == null) return false;
  return true;
}
