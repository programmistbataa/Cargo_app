import 'dart:math';

/// Оюутны кодын сүүлийн цифрийг энд тохируулна.
const studentDigit = 7;
const tariff = 2500 + 100 * studentDigit;

enum Status {
  registered('Бүртгүүлсэн', 'Бүртгэл'),
  warehouse('Агуулахад ирсэн', 'Агуулах'),
  transit('Тээвэрлэж байна', 'Тээвэр'),
  arrived('УБ-д ирсэн', 'УБ-д ирсэн'),
  delivered('Олгосон', 'Олгосон');

  const Status(this.label, this.shortLabel);
  final String label;
  final String shortLabel;

  Status? get next => this == delivered ? null : values[index + 1];
}

int price(double kg, [int rate = tariff]) => max(3000, (kg * rate).round());
bool validWeight(double? kg) => kg != null && kg > 0 && kg <= 1000;
bool canEdit(Status status) => status == Status.registered;
bool canWeigh(Status status) => status == Status.warehouse;

String? advanceError(Status from, Status to, double? kg) {
  if (to != from.next) return 'Зөвхөн нэг алхмаар урагшлуулна';
  if (to == Status.transit && !validWeight(kg)) {
    return 'Эхлээд жин бүртгэнэ үү';
  }
  return null;
}

String? phoneError(String? value) =>
    RegExp(r'^[6-9]\d{7}$').hasMatch(value ?? '')
        ? null
        : 'Утас 8 оронтой, 6–9-өөр эхэлнэ';

String? passwordError(String? value) => (value ?? '').length >= 6
    ? null
    : 'Нууц үг хамгийн багадаа 6 тэмдэгт байна';

String? trackError(String? value) =>
    RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(value ?? '')
        ? null
        : 'Трак код 8–20 латин үсэг, тоо байна';

String? requiredError(String? value) =>
    (value ?? '').trim().isEmpty ? 'Заавал бөглөнө үү' : null;

String? weightError(String? value) =>
    validWeight(double.tryParse(value ?? ''))
        ? null
        : 'Жин 0-ээс их, 1000 кг-аас ихгүй байна';

/// Нэвтрээгүй хэрэглэгчийг login руу, буруу рольтойг өөрийн нүүр рүү буцаана.
String? redirectFor(bool? isAdmin, String path) {
  if (isAdmin == null) {
    return path == '/login' || path == '/register' ? null : '/login';
  }
  final home = isAdmin ? '/admin' : '/user';
  return path == home || path.startsWith('$home/') ? null : home;
}
