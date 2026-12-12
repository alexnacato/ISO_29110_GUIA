import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/catalog/catalog_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final catalog = Catalog.fromJson('''[
    {"code":"29110-1-2","title":"Vocabulario","group":"Visión general"},
    {"code":"29110-5-1-2","title":"Perfil Básico","group":"Guías"}
  ]''');

  testWidgets('el mapa agrupa las partes y abre la ficha seleccionada', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: CatalogPage(catalog: catalog)));

    await tester.tap(find.byTooltip('Mapa de la familia'));
    await tester.pumpAndSettle();

    expect(find.text('Mapa de la familia'), findsOneWidget);
    expect(find.text('Visión general'), findsOneWidget);
    expect(find.text('Guías'), findsOneWidget);

    await tester.tap(find.text('29110-5-1-2 · Perfil Básico'));
    await tester.pumpAndSettle();

    expect(find.text('ISO/IEC 29110-5-1-2'), findsOneWidget);
    expect(find.textContaining('Ficha en revisión.'), findsOneWidget);
  });

  testWidgets('el índice también abre una ficha de la parte', (tester) async {
    await tester.pumpWidget(MaterialApp(home: CatalogPage(catalog: catalog)));

    await tester.ensureVisible(find.text('Vocabulario'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vocabulario'));
    await tester.pumpAndSettle();

    expect(find.text('ISO/IEC 29110-1-2'), findsOneWidget);
    expect(find.textContaining('Ficha en revisión.'), findsOneWidget);
  });

  testWidgets('el mapa presenta un enlace para cada una de las 14 partes', (
    tester,
  ) async {
    final fullCatalog = await Catalog.load(rootBundle);
    await tester.pumpWidget(
      MaterialApp(home: CatalogPage(catalog: fullCatalog)),
    );

    await tester.tap(find.byTooltip('Mapa de la familia'));
    await tester.pumpAndSettle();

    expect(find.byType(TextButton), findsNWidgets(14));
  });
}
