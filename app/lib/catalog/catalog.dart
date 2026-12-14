import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class CatalogPart {
  const CatalogPart({
    required this.code,
    required this.title,
    required this.group,
    this.details,
    this.familyName = 'ISO/IEC 29110',
  });

  final String code;
  final String title;
  final String group;
  final CatalogPartDetails? details;

  final String familyName;
  String get displayCode =>
      familyName == 'ISO/IEC 29110' ? 'ISO/IEC $code' : code;

  factory CatalogPart.fromJson(
    Map<String, dynamic> json, {
    CatalogPartDetails? details,
  }) => CatalogPart(
    code: json['code'] as String,
    title: json['title'] as String,
    group: json['group'] as String,
    details: details,
    familyName: json['familyName'] as String? ?? 'ISO/IEC 29110',
  );
}

enum CatalogAccess { free, paid, institutional }

enum CatalogReviewStatus { approved, pending }

enum CatalogUpdateStatus {
  replacementInPublication('Reemplazo en publicación'),
  amendmentInDevelopment('Enmienda en desarrollo'),
  publishedAmendment('Enmienda publicada');

  const CatalogUpdateStatus(this.label);
  final String label;
}

class CatalogEditionUpdate {
  const CatalogEditionUpdate({
    required this.status,
    required this.title,
    required this.note,
    required this.sourceUrl,
  });

  final CatalogUpdateStatus status;
  final String title;
  final String note;
  final Uri sourceUrl;

  factory CatalogEditionUpdate.fromJson(Map<String, dynamic> json) {
    final status = CatalogUpdateStatus.values
        .where((value) => value.name == json['status'])
        .firstOrNull;
    final title = json['title'];
    final note = json['note'];
    final url = _officialUrl(json['sourceUrl']);
    if (status == null ||
        title is! String ||
        title.trim().isEmpty ||
        note is! String ||
        note.trim().isEmpty) {
      throw const FormatException('Actualización de edición inválida.');
    }
    return CatalogEditionUpdate(
      status: status,
      title: title.trim(),
      note: note.trim(),
      sourceUrl: url,
    );
  }
}

Uri _officialUrl(Object? raw) {
  final uri = raw is String ? Uri.tryParse(raw.trim()) : null;
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw const FormatException('La fuente debe tener una URL HTTPS.');
  }
  return uri;
}

class CatalogPartDetails {
  const CatalogPartDetails({
    required this.edition,
    required this.introduction,
    required this.purpose,
    required this.audience,
    required this.profiles,
    required this.content,
    required this.relationships,
    required this.citation,
    required this.sourceUrl,
    required this.consultedOn,
    required this.access,
    this.reviewStatus = CatalogReviewStatus.approved,
    this.verifiedOn,
    this.updates = const [],
  });

  final String edition;
  final String introduction;
  final String purpose;
  final String audience;
  final String profiles;
  final String content;
  final String relationships;
  final String citation;
  final Uri sourceUrl;
  final String consultedOn;
  final CatalogAccess access;
  final CatalogReviewStatus reviewStatus;
  final String? verifiedOn;
  final List<CatalogEditionUpdate> updates;

  factory CatalogPartDetails.fromJson(Map<String, dynamic> json) {
    final reviewStatus = switch (json['reviewStatus']) {
      null || 'approved' => CatalogReviewStatus.approved,
      'pending' => CatalogReviewStatus.pending,
      _ => throw const FormatException('Estado de revisión no válido.'),
    };

    String requiredText(String key, {bool optionalWhilePending = false}) {
      final value = json[key];
      if (optionalWhilePending &&
          reviewStatus == CatalogReviewStatus.pending &&
          (value == null || value == '')) {
        return '';
      }
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Falta el campo $key en la ficha.');
      }
      return value.trim();
    }

    final sourceUrl = _officialUrl(requiredText('sourceUrl'));
    final rawUpdates = json['updates'] ?? const [];
    if (rawUpdates is! List ||
        rawUpdates.any((value) => value is! Map<String, dynamic>)) {
      throw const FormatException('La lista de actualizaciones no es válida.');
    }
    final access = CatalogAccess.values
        .where((value) => value.name == json['access'])
        .firstOrNull;
    if (access == null) {
      throw const FormatException('El tipo de acceso no es válido.');
    }

    return CatalogPartDetails(
      edition: requiredText('edition'),
      introduction: requiredText('introduction'),
      purpose: requiredText('purpose'),
      audience: requiredText('audience', optionalWhilePending: true),
      profiles: requiredText('profiles'),
      content: requiredText('content'),
      relationships: requiredText('relationships', optionalWhilePending: true),
      citation: requiredText('citation'),
      sourceUrl: sourceUrl,
      consultedOn: requiredText('consultedOn'),
      access: access,
      reviewStatus: reviewStatus,
      verifiedOn: json['verifiedOn'] == null
          ? null
          : requiredText('verifiedOn'),
      updates: List.unmodifiable(
        rawUpdates.cast<Map<String, dynamic>>().map(
          CatalogEditionUpdate.fromJson,
        ),
      ),
    );
  }
}

class Catalog {
  Catalog._(this.parts);

  final List<CatalogPart> parts;

  Future<Catalog> withPublicLibrary() async {
    try {
      final response = await http
          .get(Uri.base.resolve('/api/library'))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode != 200) return this;
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return mergeLibrary((data['parts'] as List).cast<Map<String, dynamic>>());
    } on Exception {
      return this;
    }
  }

  Catalog mergeLibrary(List<Map<String, dynamic>> additions) {
    final byCode = {for (final part in parts) part.code.toLowerCase(): part};
    for (final data in additions) {
      final code = (data['code'] as String).toLowerCase();
      if (data['archived'] == true) {
        byCode.remove(code);
      } else {
        byCode[code] = CatalogPart.fromJson(
          data,
          details: CatalogPartDetails.fromJson(data),
        );
      }
    }
    return Catalog._(List.unmodifiable(byCode.values));
  }

  factory Catalog.fromJson(
    String source, {
    Map<String, CatalogPartDetails> detailsByCode = const {},
  }) {
    final rows = jsonDecode(source) as List<dynamic>;
    final parts = rows
        .map((row) {
          final data = row as Map<String, dynamic>;
          return CatalogPart.fromJson(
            data,
            details: detailsByCode[data['code']],
          );
        })
        .toList(growable: false);
    if (parts.map((part) => part.code).toSet().length != parts.length) {
      throw const FormatException('El catálogo contiene códigos repetidos.');
    }
    if (!parts
        .map((part) => part.code)
        .toSet()
        .containsAll(detailsByCode.keys)) {
      throw const FormatException(
        'Hay fichas para códigos fuera del catálogo.',
      );
    }
    return Catalog._(List.unmodifiable(parts));
  }

  static Future<Catalog> load(AssetBundle bundle) async {
    final source = await bundle.loadString('assets/catalog.json');
    final index = jsonDecode(
      await bundle.loadString('assets/parts/index.json'),
    ) as List<dynamic>;
    final codes = <String>[];
    final seen = <String>{};
    for (final entry in index) {
      if (entry is! String ||
          !RegExp(r'^29110-(\d+-)+\d+\.json$').hasMatch(entry)) {
        throw const FormatException('Nombre de archivo de ficha no válido.');
      }
      final code = entry.substring(0, entry.length - '.json'.length);
      if (!seen.add(code)) {
        throw FormatException('Ficha repetida: $code');
      }
      codes.add(code);
    }
    final contents = await Future.wait(
      index.map((entry) => bundle.loadString('assets/parts/$entry')),
    );
    final detailsByCode = <String, CatalogPartDetails>{};
    for (var i = 0; i < codes.length; i++) {
      final code = codes[i];
      final data = jsonDecode(contents[i]) as Map<String, dynamic>;
      if (data['code'] != code) {
        throw FormatException(
          'El código de ${index[i]} no coincide con su nombre.',
        );
      }
      detailsByCode[code] = CatalogPartDetails.fromJson(data);
    }
    return Catalog.fromJson(source, detailsByCode: detailsByCode);
  }

  List<CatalogPart> search(String query) {
    final term = _fold(query.trim());
    if (term.isEmpty) return parts;
    final matches = parts.where((part) {
      final details = part.details;
      final text = [
        part.code,
        part.title,
        part.group,
        part.familyName,
        if (details != null) ...[
          details.edition,
          details.introduction,
          details.purpose,
          details.audience,
          details.profiles,
          details.content,
          details.relationships,
          details.citation,
        ],
      ].join(' ');
      return _fold(text).contains(term);
    }).toList();
    matches.sort((a, b) {
      final aExact = _fold(a.code) == term || _fold(a.displayCode) == term;
      final bExact = _fold(b.code) == term || _fold(b.displayCode) == term;
      if (aExact != bExact) return aExact ? -1 : 1;
      return parts.indexOf(a).compareTo(parts.indexOf(b));
    });
    return matches;
  }

  static String _fold(String value) => value
      .toLowerCase()
      .replaceAll(RegExp('[áàâäã]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[íìîï]'), 'i')
      .replaceAll(RegExp('[óòôöõ]'), 'o')
      .replaceAll(RegExp('[úùûü]'), 'u')
      .replaceAll('ñ', 'n');
}
