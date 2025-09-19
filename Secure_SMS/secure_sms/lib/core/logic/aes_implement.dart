import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

class AesImplement {
  static final _algo = AesGcm.with256bits();
  static final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000, // >=100k
    bits: 256,
  );

  /// Trả về Base64 của: salt(16) || nonce(12) || ciphertext || tag(16)
  static Future<String> encrypt({
    required String plaintext,
    required String password,
  }) async {
    // 1) Sinh salt & nonce
    final salt = _randomBytes(16);
    final nonce = _randomBytes(12);

    // 2) Derive key từ password
    final secretKey = await _deriveKey(password, salt);

    // 3) Encrypt
    final secretBox = await _algo.encrypt(
      utf8.encode(plaintext),
      secretKey: secretKey,
      nonce: nonce,
    );

    // 4) Gói salt + nonce + cipher + tag -> base64 để lưu/truyền
    final data = Uint8List.fromList([
      ...salt,
      ...nonce,
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);
    return base64Encode(data);
  }

  static Future<String> decrypt({
    required String base64Data,
    required String password,
  }) async {
    final data = base64Decode(base64Data);
    if (data.length < 16 + 12 + 16) {
      throw ArgumentError('Dữ liệu không hợp lệ');
    }
    // Tách salt, nonce, ciphertext, tag
    final salt = data.sublist(0, 16);
    final nonce = data.sublist(16, 28);
    final mac = Mac(data.sublist(data.length - 16));
    final cipherText = data.sublist(28, data.length - 16);

    final secretKey = await _deriveKey(password, salt);

    final box = SecretBox(cipherText, nonce: nonce, mac: mac);
    final clear = await _algo.decrypt(box, secretKey: secretKey);
    return utf8.decode(clear);
  }

  static Future<SecretKey> _deriveKey(String password, List<int> salt) {
    return _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
  }

  // static List<int> _randomBytes(int n) {
  //   final rnd = Cryptography.instance.newRandom();
  //   return rnd.nextBytes(n);
  // }

  static Uint8List _randomBytes(int length) {
    final rand = Random.secure(); // random cryptographic
    return Uint8List.fromList(List<int>.generate(length, (_) => rand.nextInt(256)));
  }
}
