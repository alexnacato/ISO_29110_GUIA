import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'auth_store.dart';

/// Comprueba la sesión en el servicio, no solo en la interfaz Flutter.
class RequestSecurity {
  RequestSecurity(this.auth);

  final AuthStore auth;

  String? token(Request request) {
    final header = request.headers['cookie'];
    if (header == null) return null;
    for (final cookie in header.split(';')) {
      final separator = cookie.indexOf('=');
      if (separator < 0) continue;
      if (cookie.substring(0, separator).trim() == 'iso29110_session') {
        return cookie.substring(separator + 1).trim();
      }
    }
    return null;
  }

  ActiveSession? session(Request request) {
    final value = token(request);
    return value == null ? null : auth.authenticate(value);
  }

  bool validCsrf(Request request, ActiveSession session) => _constantTimeEqual(
    request.headers['x-csrf-token'] ?? '',
    session.csrfToken,
  );

  bool _constantTimeEqual(String left, String right) {
    final a = utf8.encode(left);
    final b = utf8.encode(right);
    var difference = a.length ^ b.length;
    for (var i = 0; i < a.length || i < b.length; i++) {
      difference |= (i < a.length ? a[i] : 0) ^ (i < b.length ? b[i] : 0);
    }
    return difference == 0;
  }
}
