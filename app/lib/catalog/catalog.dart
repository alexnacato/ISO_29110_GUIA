import 'dart:convert';

import 'package:flutter/services.dart';

class CatalogPart {
  const CatalogPart({
    required this.code,
    required this.title,
    required this.group,
  });

  final String code;
  final String title;
  final String group;

  factory CatalogPart.fromJson(Map<String, dynamic> json) => CatalogPart(
    code: json['code'] as String,
    title: json['title'] as String,
    group: json['group'] as String,
  );
}

class Catalog {
  Catalog._(this.parts);

  final List<CatalogPart> parts;

  factory Catalog.fromJson(String source) {
    final rows = jsonDecode(source) as List<dynamic>;
    final parts = rows
        .map((row) => CatalogPart.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
    if (parts.map((part) => part.code).toSet().length != parts.length) {
      throw const FormatException('El catálogo contiene códigos repetidos.');
    }
    return Catalog._(List.unmodifiable(parts));
  }

  static Future<Catalog> load(AssetBundle bundle) async {
    final source = await bundle.loadString('assets/catalog.json');
    return Catalog.fromJson(source);
  }

  List<CatalogPart> search(String query) {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return parts;
    return parts
        .where((part) {
          return part.code.toLowerCase().contains(term) ||
              part.title.toLowerCase().contains(term);
        })
        .toList(growable: false);
  }
}
