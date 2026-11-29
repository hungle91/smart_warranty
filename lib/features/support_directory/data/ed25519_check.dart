import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// False for a missing or malformed key, so the directory stays unused.
Future<bool> verifyEd25519(
  String publicKeyBase64,
  List<int> data,
  List<int> signature,
) async {
  final List<int> key;
  try {
    key = base64.decode(publicKeyBase64);
  } on FormatException {
    return false;
  }
  if (key.length != 32 || signature.length != 64) return false;
  return Ed25519().verify(
    data,
    signature: Signature(
      signature,
      publicKey: SimplePublicKey(key, type: KeyPairType.ed25519),
    ),
  );
}
