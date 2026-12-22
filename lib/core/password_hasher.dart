import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

String newSalt() {
  final r = Random.secure();
  return base64Encode(List.generate(16, (_) => r.nextInt(256)));
}

String hashPassword(String password, String salt) =>
    sha256.convert(utf8.encode('$salt:$password')).toString();
