/// Dart port of MyVault's encryption. MUST stay byte-compatible with the
/// Python version (see VAULT_FORMAT.md): scrypt (N=2^17,r=8,p=1) -> AES-256-GCM,
/// where the stored `data` is ciphertext followed by the 16-byte GCM tag.
///
/// PointyCastle's GCMBlockCipher already appends/consumes the tag in exactly
/// that layout, and its Scrypt matches Python's, so files interoperate.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

const _magic = 'MYVAULT';
const _formatVersion = 1;
// OWASP minimum. Vaults written at 32768 (before 0.8.1) still open: n is read
// from the file, and Vault.open() upgrades them.
const _scryptN = 1 << 17;
const _scryptR = 8;
const _scryptP = 1;
const _keyLen = 32;
const _saltLen = 16;
const _nonceLen = 12;
const _tagBits = 128;

class WrongPasswordException implements Exception {
  final String message;
  WrongPasswordException([this.message = 'Wrong master password.']);
  @override
  String toString() => message;
}

class VaultFormatException implements Exception {
  final String message;
  VaultFormatException([this.message = 'Unrecognized vault file.']);
  @override
  String toString() => message;
}

Uint8List _randomBytes(int n) {
  final rnd = Random.secure();
  return Uint8List.fromList(List<int>.generate(n, (_) => rnd.nextInt(256)));
}

Uint8List _deriveKey(
  String password,
  Uint8List salt,
  int n,
  int r,
  int p,
  int dkLen,
) {
  final derivator = Scrypt()..init(ScryptParameters(n, r, p, dkLen, salt));
  return derivator.process(Uint8List.fromList(utf8.encode(password)));
}

Uint8List _gcm(
  bool forEncryption,
  Uint8List key,
  Uint8List nonce,
  Uint8List input,
) {
  final cipher = GCMBlockCipher(AESEngine())
    ..init(
      forEncryption,
      AEADParameters(KeyParameter(key), _tagBits, nonce, Uint8List(0)),
    );
  return cipher.process(input);
}

/// The key scrypt made from the master password, and its salt. A Vault keeps
/// it while open, so saving doesn't re-run scrypt (slow on purpose: over a
/// second on a phone) on the UI thread after every edit. Every save still
/// gets a fresh random nonce, which is what AES-GCM needs.
class VaultKey {
  final Uint8List salt, key;
  VaultKey(this.salt, this.key);

  /// A new random salt and its key at today's cost. Slow: not on the UI thread.
  factory VaultKey.fresh(String password) {
    final salt = _randomBytes(_saltLen);
    return VaultKey(
      salt,
      _deriveKey(password, salt, _scryptN, _scryptR, _scryptP, _keyLen),
    );
  }
}

/// Encrypt raw bytes into a full MyVault file (UTF-8 JSON envelope).
/// Pass [vk] (made from the same [password]) to skip scrypt.
Uint8List encryptBytes(Uint8List plaintext, String password, [VaultKey? vk]) {
  vk ??= VaultKey.fresh(password);
  final salt = vk.salt;
  final nonce = _randomBytes(_nonceLen);
  final data = _gcm(true, vk.key, nonce, plaintext); // ciphertext + tag

  final envelope = {
    'magic': _magic,
    'version': _formatVersion,
    'kdf': {
      'algo': 'scrypt',
      'n': _scryptN,
      'r': _scryptR,
      'p': _scryptP,
      'dklen': _keyLen,
      'salt': base64.encode(salt),
    },
    'cipher': {
      'algo': 'AES-256-GCM',
      'nonce': base64.encode(nonce),
      'data': base64.encode(data),
    },
  };
  return Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent('  ').convert(envelope)),
  );
}

/// Decrypt a MyVault file. Throws [WrongPasswordException] on bad password/tamper.
Uint8List decryptBytes(Uint8List fileBytes, String password) =>
    decryptWithKey(fileBytes, password).$1;

/// [decryptBytes] plus the key to save with, or null when the file was written
/// at an older cost (then a new key is needed, which upgrades the file).
(Uint8List, VaultKey?) decryptWithKey(Uint8List fileBytes, String password) {
  final Map<String, dynamic> envelope;
  try {
    envelope = jsonDecode(utf8.decode(fileBytes)) as Map<String, dynamic>;
  } catch (_) {
    throw VaultFormatException('File is not valid MyVault data.');
  }
  if (envelope['magic'] != _magic) {
    throw VaultFormatException('This is not a MyVault file.');
  }
  final Uint8List salt, nonce, data;
  final int n, r, p, dkLen;
  try {
    final kdf = envelope['kdf'] as Map<String, dynamic>;
    salt = base64.decode(kdf['salt'] as String);
    n = kdf['n'] as int;
    r = kdf['r'] as int;
    p = kdf['p'] as int;
    dkLen = kdf['dklen'] as int;
    final cipher = envelope['cipher'] as Map<String, dynamic>;
    nonce = base64.decode(cipher['nonce'] as String);
    data = base64.decode(cipher['data'] as String);
  } catch (_) {
    throw VaultFormatException('The vault file is corrupt or unreadable.');
  }
  final key = _deriveKey(password, salt, n, r, p, dkLen);
  final Uint8List clear;
  try {
    clear = _gcm(false, key, nonce, data);
  } on InvalidCipherTextException {
    throw WrongPasswordException(
      'Wrong master password (or the file was altered).',
    );
  }
  final current =
      n == _scryptN && r == _scryptR && p == _scryptP && dkLen == _keyLen;
  return (clear, current ? VaultKey(salt, key) : null);
}
