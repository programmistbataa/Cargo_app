import 'dart:math';

/// Оюутны кодын сүүлийн цифр. ӨӨРИЙНХӨӨРӨӨ СОЛИНО.
const studentDigit = 7;
const tariff = 2500 + 100 * studentDigit;

enum Status {
  registered('Бүртгүүлсэн'),
  warehouse('Агуулахад ирсэн'),
  transit('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');

  const Status(this.label);
  final String label;
  Status? get next => this == delivered ? null : values[index + 1];
}

int price(double kg, [int rate = tariff]) => max(3000, (kg * rate).round());
bool validWeight(double? kg) => kg != null && kg > 0 && kg <= 1000;
bool canEdit(Status s) => s == Status.registered;
bool canWeigh(Status s) => s == Status.warehouse;

String? advanceError(Status from, Status to, double? kg) {
  if (to != from.next) return 'Зөвхөн нэг алхам урагшилна';
  if (to == Status.transit && !validWeight(kg)) return 'Эхлээд жин бүртгэнэ үү';
  return null;
}

String? phoneError(String? v) =>
    RegExp(r'^[6-9]\d{7}$').hasMatch(v ?? '') ? null : '8 оронтой, 6–9-өөр эхэлнэ';
String? passwordError(String? v) =>
    (v ?? '').length >= 6 ? null : 'Хамгийн багадаа 6 тэмдэгт';
String? trackError(String? v) => RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(v ?? '')
    ? null
    : '8–20 латин үсэг, тоо';
String? requiredError(String? v) =>
    (v ?? '').trim().isEmpty ? 'Заавал бөглөнө' : null;
String? weightError(String? v) =>
    validWeight(double.tryParse(v ?? '')) ? null : '0-ээс их, 1000 хүртэл';

/// Router-ийн хамгаалалт. null бол шилжүүлэхгүй.
String? redirectFor(bool? isAdmin, String path) {
  if (isAdmin == null) {
    return path == '/login' || path == '/register' ? null : '/login';
  }
  final home = isAdmin ? '/admin' : '/user';
  return path == home || path.startsWith('$home/') ? null : home;
}
