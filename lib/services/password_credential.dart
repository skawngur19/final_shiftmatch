import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class PasswordCredential {
  const PasswordCredential({
    required this.salt,
    required this.hash,
  });

  static const int _iterations = 120000;

  final String salt;
  final String hash;

  factory PasswordCredential.create(String password) {
    final random = Random.secure();
    final saltBytes = List<int>.generate(16, (_) => random.nextInt(256));
    return PasswordCredential(
      salt: base64Encode(saltBytes),
      hash: _derive(password, saltBytes),
    );
  }

  factory PasswordCredential.fromJson(Map<String, dynamic> json) {
    final salt = json['salt'];
    final hash = json['hash'];
    if (salt is! String || hash is! String) {
      throw const FormatException('Invalid password credential record.');
    }
    return PasswordCredential(salt: salt, hash: hash);
  }

  bool matches(String password) =>
      _derive(password, base64Decode(salt)) == hash;

  Map<String, String> toJson() => {'salt': salt, 'hash': hash};

  static String _derive(String password, List<int> salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final block = Uint8List(salt.length + 4)
      ..setRange(0, salt.length, salt)
      ..[salt.length + 3] = 1;
    var u = hmac.convert(block).bytes;
    final result = Uint8List.fromList(u);

    for (var iteration = 1; iteration < _iterations; iteration++) {
      u = hmac.convert(u).bytes;
      for (var i = 0; i < result.length; i++) {
        result[i] ^= u[i];
      }
    }
    return base64Encode(result);
  }
}
