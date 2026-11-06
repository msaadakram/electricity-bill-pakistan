import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/pointycastle.dart';

/// Decrypts the values the original Android app shipped inside its build config.
///
/// The original `EncryptionUtils` derived a key with PBKDF2 (HMAC-SHA256) from a
/// passphrase and the stored salt, then decrypted the payload with AES in CBC
/// mode. The stored format is `base64(salt) : base64(iv || ciphertext)`.
///
/// Returns `null` when the payload cannot be decoded so that callers can fall
/// back to their bundled defaults.
abstract final class BillCrypto {
  static const _iterations = 65536;
  static const _keyLengthInBytes = 32;
  static const _ivLengthInBytes = 16;

  static String? decrypt(String payload, String passphrase) {
    try {
      final parts = payload.split(':');
      if (parts.length != 2) {
        return null;
      }

      final salt = base64Decode(parts[0].trim());
      final encrypted = base64Decode(parts[1].trim());
      if (salt.isEmpty || encrypted.length <= _ivLengthInBytes) {
        return null;
      }

      final key = _deriveKey(passphrase: passphrase, salt: salt);
      final iv = Uint8List.sublistView(encrypted, 0, _ivLengthInBytes);
      final cipherText = Uint8List.sublistView(encrypted, _ivLengthInBytes);

      final cipher = PaddedBlockCipher('AES/CBC/PKCS7')
        ..init(
          false,
          PaddedBlockCipherParameters<ParametersWithIV<KeyParameter>, Null>(
            ParametersWithIV<KeyParameter>(KeyParameter(key), iv),
            null,
          ),
        );

      return utf8.decode(cipher.process(cipherText));
    } on Object {
      return null;
    }
  }

  /// Encrypts [plainText] with the same scheme as [decrypt].
  ///
  /// Used by tests to produce fresh ciphertext for round-trip checks.
  static String encrypt({
    required String plainText,
    required String passphrase,
    Uint8List? salt,
  }) {
    final actualSalt = salt ?? Uint8List.fromList(List<int>.filled(8, 7));
    final key = _deriveKey(passphrase: passphrase, salt: actualSalt);

    final iv = Uint8List.fromList(List<int>.filled(16, 3));
    final cipher = PaddedBlockCipher('AES/CBC/PKCS7')
      ..init(
        true,
        PaddedBlockCipherParameters<ParametersWithIV<KeyParameter>, Null>(
          ParametersWithIV<KeyParameter>(KeyParameter(key), iv),
          null,
        ),
      );

    final cipherText = cipher.process(
      Uint8List.fromList(utf8.encode(plainText)),
    );
    return '${base64Encode(actualSalt)}:'
        '${base64Encode(Uint8List.fromList(<int>[...iv, ...cipherText]))}';
  }

  static Uint8List _deriveKey({
    required String passphrase,
    required List<int> salt,
  }) {
    final derivator = KeyDerivator('SHA-256/HMAC/PBKDF2')
      ..init(
        Pbkdf2Parameters(
          Uint8List.fromList(salt),
          _iterations,
          _keyLengthInBytes,
        ),
      );

    return derivator.process(Uint8List.fromList(utf8.encode(passphrase)));
  }
}
