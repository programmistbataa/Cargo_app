String normalizeTrack(String v) => v.trim().toUpperCase();

String? validateName(String? v) =>
    (v ?? '').trim().isEmpty ? 'Нэрээ оруулна уу' : null;

String? validatePhone(String? v) => RegExp(r'^[6-9]\d{7}$').hasMatch(v ?? '')
    ? null
    : 'Утас 8 оронтой, 6-9-өөр эхэлнэ';

String? validatePassword(String? v) =>
    (v ?? '').length >= 6 ? null : 'Нууц үг 6-аас дээш тэмдэгт';

String? validateTrack(String? v) =>
    RegExp(r'^[A-Z0-9]{8,20}$').hasMatch(normalizeTrack(v ?? ''))
        ? null
        : 'Трак код 8-20 латин үсэг, тоо';

String? validateWeight(String? v) {
  final w = double.tryParse((v ?? '').trim());
  return w != null && w > 0 && w <= 1000 ? null : '0-ээс их, 1000 кг хүртэл';
}
