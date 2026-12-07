import 'dart:convert';

import 'package:flutter/services.dart';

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
      familyName == 'ISO/IEC 29110' ? 'ISO/IEC $code' : '$familyName · $code';

  factory CatalogPart.fromJson(
    Map<String, dynamic> json, {
    CatalogPartDetails? details,
  }) => CatalogPart(
    code: json['code'] as String,
    title: json['title'] as String,
    group: json['group'] as String,
    details: details,
  );
}

enum CatalogAccess { free, paid, institutional }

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

  factory CatalogPartDetails.fromJson(Map<String, dynamic> json) {
    String requiredText(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Falta el campo $key en la ficha.');
      }
      return value.trim();
    }

    final sourceUrl = Uri.tryParse(requiredText('sourceUrl'));
    if (sourceUrl == null ||
        sourceUrl.scheme != 'https' ||
        sourceUrl.host.isEmpty) {
      throw const FormatException('La fuente debe tener una URL HTTPS.');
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
      audience: requiredText('audience'),
      profiles: requiredText('profiles'),
      content: requiredText('content'),
      relationships: requiredText('relationships'),
      citation: requiredText('citation'),
      sourceUrl: sourceUrl,
      consultedOn: requiredText('consultedOn'),
      access: access,
    );
  }
}

class Catalog {
  Catalog._(this.parts);

  final List<CatalogPart> parts;

  Catalog withContent(
    List<Map<String, dynamic>> families,
    List<Map<String, dynamic>> changes,
  ) {
    final activeFamilies = {
      for (final family in families)
        if (family['active'] == true)
          family['id'] as int: family['name'] as String,
    };
    final byCode = {
      for (final part in parts)
        if (activeFamilies.values.contains(part.familyName)) part.code: part,
    };
    for (final data in changes) {
      final code = data['code'] as String;
      final familyName = activeFamilies[data['familyId']];
      if (data['active'] != true || familyName == null) {
        byCode.remove(code);
        continue;
      }
      byCode[code] = CatalogPart(
        code: code,
        title: data['title'] as String,
        group: data['group'] as String,
        familyName: familyName,
        details: CatalogPartDetails.fromJson(data),
      );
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
    final detailsByCode = <String, CatalogPartDetails>{};
    for (final entry in index) {
      if (entry is! String ||
          !RegExp(r'^29110-(\d+-)+\d+\.json$').hasMatch(entry)) {
        throw const FormatException('Nombre de archivo de ficha no válido.');
      }
      final code = entry.substring(0, entry.length - '.json'.length);
      if (detailsByCode.containsKey(code)) {
        throw FormatException('Ficha repetida: $code');
      }
      final data = jsonDecode(
        await bundle.loadString('assets/parts/$entry'),
      ) as Map<String, dynamic>;
      if (data['code'] != code) {
        throw FormatException('El código de $entry no coincide con su nombre.');
      }
      detailsByCode[code] = CatalogPartDetails.fromJson(data);
    }
    return Catalog.fromJson(source, detailsByCode: detailsByCode);
  }

  List<CatalogPart> search(String query) {
    final term = _fold(query.trim());
    if (term.isEmpty) return parts;
    return parts
        .where((part) {
          final details = part.details;
          final text = [
            part.code,
            part.familyName,
            part.title,
            part.group,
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
        })
        .toList(growable: false);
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
