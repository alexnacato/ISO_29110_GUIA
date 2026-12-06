import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/catalog/catalog_page.dart';

void main() {
  final catalog = Catalog.fromJson('''[
    {"code":"29110-1-2","title":"Vocabulario","group":"Visión general"},
    {"code":"29110-5-1-2","title":"Perfil Básico","group":"Guías"}
  ]''');

  testWidgets('muestra las partes agrupadas y permite buscar por código', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: CatalogPage(catalog: catalog)));

    expect(find.text('Visión general'), findsOneWidget);
    expect(find.text('Guías'), findsOneWidget);
    expect(find.text('Vocabulario'), findsOneWidget);
    expect(find.text('Perfil Básico'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '5-1-2');
    await tester.pump();

    expect(find.text('Perfil Básico'), findsOneWidget);
    expect(find.text('Vocabulario'), findsNothing);
  });

  testWidgets('informa cuando la búsqueda no tiene resultados', (tester) async {
    await tester.pumpWidget(MaterialApp(home: CatalogPage(catalog: catalog)));

    await tester.enterText(find.byType(TextField), 'inexistente');
    await tester.pump();

    expect(find.text('No se encontraron partes.'), findsOneWidget);
  });
}
