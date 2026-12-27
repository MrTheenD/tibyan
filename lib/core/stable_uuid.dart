import 'dart:convert';

import 'package:crypto/crypto.dart';

/// A UUID that is the same on every device for the same [key] (SHA-1 name
/// based, as RFC 4122 version 5 lays it out), so a row two devices each make
/// for the same thing (a hifz unit or verse, a session counted for a khatma,
/// a khatma started again) is one row when synced.
String stableUuid(String key) {
  final b = sha1.convert(utf8.encode('tibyan:$key')).bytes.sublist(0, 16);
  b[6] = (b[6] & 0x0f) | 0x50;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}
