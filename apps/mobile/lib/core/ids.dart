import 'dart:math';

final Random _secureRandom = Random.secure();

/// Identifiant UUIDv7 (RFC 9562) : trié dans le temps, généré sur le
/// téléphone, utilisable hors connexion comme identifiant d'opération et
/// comme clé d'idempotence.
String newUuidV7({DateTime? now, Random? random}) {
  final ms = (now ?? DateTime.now()).millisecondsSinceEpoch;
  final rnd = random ?? _secureRandom;
  final bytes = List<int>.filled(16, 0);
  for (var i = 0; i < 6; i++) {
    bytes[i] = (ms >> (8 * (5 - i))) & 0xff;
  }
  for (var i = 6; i < 16; i++) {
    bytes[i] = rnd.nextInt(256);
  }
  bytes[6] = (bytes[6] & 0x0f) | 0x70; // version 7
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // variante RFC
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Code court lisible (majuscules et chiffres sans 0/O ni 1/I).
String shortCode(int length, {Random? random}) {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final rnd = random ?? _secureRandom;
  return List.generate(length, (_) => alphabet[rnd.nextInt(alphabet.length)])
      .join();
}
