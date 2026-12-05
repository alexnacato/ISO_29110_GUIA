import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el catálogo contiene las 14 partes individuales de la guía', () async {
    final catalog = await Catalog.load(rootBundle);

    expect(catalog.parts, hasLength(14));
    expect(catalog.parts.map((part) => part.code).toSet(), hasLength(14));
    expect(
      catalog.parts.where((part) => part.code == '29110-5-6-1'),
      hasLength(1),
    );
    expect(
      catalog.parts.where((part) => part.code == '29110-5-6-2'),
      hasLength(1),
    );
  });

  test('la búsqueda encuentra código y título sin distinguir mayúsculas', () {
    final catalog = Catalog.fromJson('''[
      {"code":"29110-5-1-2","title":"Perfil Básico","group":"Guías"},
      {"code":"29110-3-1","title":"Guía de evaluación","group":"Evaluación y certificación"}
    ]''');

    expect(catalog.search('BÁSICO').single.code, '29110-5-1-2');
    expect(catalog.search('3-1').single.code, '29110-3-1');
  });
}
