import 'package:flutter/foundation.dart';

/// Reads an optional 6-character `?code=` query parameter when launched from a QR link.
String? readInitialJoinCode() {
  final raw = Uri.base.queryParameters['code']?.trim().toUpperCase();
  if (raw == null || raw.isEmpty) return null;
  if (RegExp(r'^[A-Z0-9]{6}$').hasMatch(raw)) {
    return raw;
  }
  return null;
}

/// Builds the QR payload string for a room code.
///
/// On web, produces a direct shareable link (`<origin>/?code=XXXXXX`).
/// On non-web targets, encodes the raw join code.
String buildRoomQrPayload(String code) {
  final normalized = code.trim().toUpperCase();
  if (kIsWeb && Uri.base.hasAuthority) {
    return Uri(
      scheme: Uri.base.scheme,
      host: Uri.base.host,
      port: Uri.base.hasPort ? Uri.base.port : null,
      path: '/',
      queryParameters: {'code': normalized},
    ).toString();
  }
  return normalized;
}
