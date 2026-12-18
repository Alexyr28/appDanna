import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// A letter stored encrypted: only the right password can read it, so the
/// plaintext never ships in the public bundle or the repo.
///
/// Scheme: password normalized (whitespace removed, lower-cased) →
/// PBKDF2-HMAC-SHA256 ([iterations], 16-byte salt) → AES-256-GCM
/// (12-byte nonce, 16-byte tag appended to [cipherText]).
/// Generate with `dart run tool/encrypt_letter.dart <file> <password>`.
class EncryptedLetter {
  final String salt;
  final String nonce;
  final String cipherText;

  const EncryptedLetter({
    required this.salt,
    required this.nonce,
    required this.cipherText,
  });
}

const int iterations = 100000;
const int _macLength = 16;

String normalizePassword(String s) =>
    s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

Future<SecretKey> _deriveKey(String password, List<int> salt) {
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: iterations,
    bits: 256,
  );
  return pbkdf2.deriveKey(
    secretKey: SecretKey(utf8.encode(normalizePassword(password))),
    nonce: salt,
  );
}

/// Returns the letter text, or `null` if [password] is wrong.
Future<String?> decryptLetter(EncryptedLetter letter, String password) async {
  try {
    final salt = base64.decode(letter.salt);
    final nonce = base64.decode(letter.nonce);
    final data = base64.decode(letter.cipherText);
    final key = await _deriveKey(password, salt);
    final box = SecretBox(
      data.sublist(0, data.length - _macLength),
      nonce: nonce,
      mac: Mac(data.sublist(data.length - _macLength)),
    );
    final clear = await AesGcm.with256bits().decrypt(box, secretKey: key);
    return utf8.decode(clear);
  } on SecretBoxAuthenticationError {
    return null;
  } on FormatException {
    return null;
  }
}

/// Encrypts [text] with [password]; used by `tool/encrypt_letter.dart`.
Future<EncryptedLetter> encryptLetter(String text, String password) async {
  final algorithm = AesGcm.with256bits();
  final salt = SecretKeyData.random(length: 16).bytes;
  final key = await _deriveKey(password, salt);
  final box = await algorithm.encrypt(utf8.encode(text), secretKey: key);
  return EncryptedLetter(
    salt: base64.encode(salt),
    nonce: base64.encode(box.nonce),
    cipherText: base64.encode([...box.cipherText, ...box.mac.bytes]),
  );
}
