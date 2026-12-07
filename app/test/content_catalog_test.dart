import 'package:flutter_test/flutter_test.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';

void main() {
  test(
    'combina fichas del servicio, oculta desactivadas y muestra su familia',
    () {
      final bundled = Catalog.fromJson(
        '[{"code":"29110-5-1-2","title":"Original","group":"Perfil básico"},{"code":"29110-5-6-2","title":"Otra","group":"Perfil organizacional"}]',
      );
      final families = <Map<String, dynamic>>[
        {'id': 1, 'name': 'ISO/IEC 29110', 'active': true},
        {'id': 2, 'name': 'ISO 9001', 'active': true},
      ];
      Map<String, dynamic> part(
        String code,
        int familyId, {
        bool active = true,
      }) => {
        'familyId': familyId,
        'code': code,
        'title': 'Título actualizado',
        'group': 'Calidad',
        'edition': '2026',
        'introduction': 'Introducción',
        'purpose': 'Propósito',
        'audience': 'Equipos',
        'profiles': 'Perfil',
        'content': 'Contenido',
        'relationships': 'Relación',
        'citation': 'Referencia',
        'sourceUrl': 'https://example.org/fuente',
        'consultedOn': '2026-12-07',
        'access': 'free',
        'active': active,
      };
      final catalog = bundled.withContent(families, [
        part('29110-5-1-2', 1),
        part('29110-5-6-2', 1, active: false),
        part('9001:2026', 2),
      ]);

      expect(catalog.parts.map((part) => part.code), [
        '29110-5-1-2',
        '9001:2026',
      ]);
      expect(catalog.parts.first.title, 'Título actualizado');
      expect(catalog.parts.last.displayCode, 'ISO 9001 · 9001:2026');
      expect(catalog.parts.last.details!.consultedOn, '2026-12-07');
    },
  );
}
