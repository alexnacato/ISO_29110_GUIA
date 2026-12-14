import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

import 'auth_store.dart';
import 'library_store.dart';
import 'request_security.dart';

class LibraryApi {
  LibraryApi(this.library, AuthStore auth) : security = RequestSecurity(auth);

  final LibraryStore library;
  final RequestSecurity security;

  Handler get handler =>
      (Router()
            ..get('/api/library', (_) => _list(admin: false))
            ..get(
              '/api/admin/library',
              (Request request) => _guard(request) ?? _list(admin: true),
            )
            ..put('/api/admin/library/families', _saveFamily)
            ..put('/api/admin/library/parts', _savePart))
          .call;

  Response _list({required bool admin}) => _json(200, {
    'families': library.families(admin: admin),
    'parts': library.parts(admin: admin),
  });

  Future<Response> _saveFamily(Request request) => _save(request, (data) {
    final code = data['code'];
    final name = data['name'];
    if (!_validCode(code) ||
        name is! String ||
        name.trim().isEmpty ||
        name.length > 100 ||
        data['archived'] is! bool ||
        code == '29110') {
      throw const FormatException(
        'Introduce un código y un nombre de familia válidos.',
      );
    }
    library.saveFamily(code as String, name.trim(), data['archived'] as bool);
  });

  Future<Response> _savePart(Request request) => _save(request, (data) {
    final code = data['code'];
    final family = data['familyCode'];
    if (!_validCode(code) || !_validCode(family) || data['archived'] is! bool) {
      throw const FormatException('Introduce un código y una familia válidos.');
    }
    String field(String name, int maximum, {bool optional = false}) {
      final value = data[name];
      if (value is! String ||
          value.length > maximum ||
          (!optional && value.trim().isEmpty)) {
        throw const FormatException('Revisa los campos de la ficha.');
      }
      return value.trim();
    }

    final url = Uri.tryParse(field('sourceUrl', 2048));
    final access = field('access', 20);
    if (url == null ||
        url.scheme != 'https' ||
        url.host.isEmpty ||
        !const {'free', 'paid', 'institutional'}.contains(access)) {
      throw const FormatException(
        'Verifica el enlace HTTPS y el tipo de acceso.',
      );
    }
    final part = {
      'title': field('title', 220),
      'group': field('group', 100),
      'edition': field('edition', 80),
      'introduction': field('introduction', 4000),
      'purpose': field('purpose', 4000),
      'audience': field('audience', 4000, optional: true),
      'profiles': field('profiles', 4000),
      'content': field('content', 6000),
      'relationships': field('relationships', 4000, optional: true),
      'citation': field('citation', 2000),
      'sourceUrl': url.toString(),
      'access': access,
      'consultedOn': field('consultedOn', 40),
      'reviewStatus': 'pending',
    };
    library.savePart(
      code as String,
      family as String,
      part,
      data['archived'] as bool,
    );
  });

  bool _validCode(Object? code) =>
      code is String &&
      RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$').hasMatch(code);

  Future<Response> _save(
    Request request,
    void Function(Map<String, dynamic>) action,
  ) async {
    final denied = _guard(request, write: true);
    if (denied != null) return denied;
    final bytes = <int>[];
    await for (final chunk in request.read()) {
      if (bytes.length + chunk.length > 128 * 1024) return Response(413);
      bytes.addAll(chunk);
    }
    final recheck = _guard(request, write: true);
    if (recheck != null) return recheck;
    try {
      final data = jsonDecode(utf8.decode(bytes));
      if (data is! Map<String, dynamic>)
        throw const FormatException('Datos inválidos.');
      action(data);
      return _list(admin: true);
    } on FormatException catch (error) {
      return _json(400, {'error': error.message});
    } on SqliteException {
      return _json(409, {
        'error': 'No se pudo guardar. Comprueba que la familia exista.',
      });
    }
  }

  Response? _guard(Request request, {bool write = false}) {
    final session = security.session(request);
    if (session == null) return Response(401);
    if (session.user.role != UserRole.administrator ||
        (write && !security.validCsrf(request, session)))
      return Response(403);
    return null;
  }

  Response _json(int status, Map<String, Object?> data) => Response(
    status,
    body: jsonEncode(data),
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  );
}
