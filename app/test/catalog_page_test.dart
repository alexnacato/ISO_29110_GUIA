import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/catalog/catalog_page.dart';

void main() {
  testWidgets('muestra la cuenta y la acción adecuada al consultor', (
    tester,
  ) async {
    final catalog = Catalog.fromJson(
      '[{"code":"29110-3-1","title":"Evaluación","group":"Guías"}]',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogPage(
          catalog: catalog,
          sessionName: 'Leidy',
          sessionRole: 'consultant',
          onLogout: () {},
          onEvaluations: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Leidy · Consultor'), findsOneWidget);
    expect(find.text('Consultar evaluaciones'), findsOneWidget);
  });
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
    await tester.ensureVisible(find.text('Mostrar todas las partes'));
    await tester.tap(find.text('Mostrar todas las partes'));
    await tester.pumpAndSettle();
    expect(find.text('2 de 2 partes'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets('combina búsqueda y filtro de categoría', (tester) async {
    await tester.pumpWidget(MaterialApp(home: CatalogPage(catalog: catalog)));
    await tester.ensureVisible(find.text('Guías · 1'));
    await tester.tap(find.text('Guías · 1'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil Básico'), findsOneWidget);
    expect(find.text('Vocabulario'), findsNothing);
    await tester.enterText(find.byType(TextField), 'vocabulario');
    await tester.pump();
    expect(find.text('No se encontraron partes.'), findsOneWidget);
    await tester.ensureVisible(find.text('Mostrar todas las partes'));
    await tester.tap(find.text('Mostrar todas las partes'));
    await tester.pumpAndSettle();
    expect(find.text('2 de 2 partes'), findsOneWidget);
  });

  testWidgets(
    'la vista de escritorio permite previsualizar y abrir una parte',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(home: CatalogPage(catalog: catalog)));
      await tester.ensureVisible(find.text('Perfil Básico'));
      await tester.tap(find.text('Perfil Básico'));
      await tester.pumpAndSettle();
      expect(find.text('Categoría: Guías'), findsOneWidget);
      await tester.ensureVisible(find.text('Abrir ficha'));
      await tester.tap(find.text('Abrir ficha'));
      await tester.pumpAndSettle();
      expect(find.text('ISO/IEC 29110-5-1-2'), findsOneWidget);
    },
  );

  test('busca sin tildes en título y en los datos de una ficha', () {
    final details = CatalogPartDetails.fromJson({
      'edition': '2020',
      'introduction': 'Revisión de procesos de gestión.',
      'purpose': 'Apoyar la evaluación.',
      'audience': 'Equipos pequeños.',
      'profiles': 'Perfil Básico.',
      'content': 'Tareas y productos.',
      'relationships': 'Parte 4-1.',
      'citation': 'ISO/IEC (2020).',
      'sourceUrl': 'https://www.iso.org/standard/71951.html',
      'consultedOn': '2026-12-06',
      'access': 'paid',
    });
    final withDetails = Catalog.fromJson(
      '[{"code":"29110-3-1","title":"Guía de evaluación","group":"Evaluación"}]',
      detailsByCode: {'29110-3-1': details},
    );

    expect(withDetails.search('evaluacion'), hasLength(1));
    expect(withDetails.search('gestion'), hasLength(1));
    expect(withDetails.search('pequenos'), hasLength(1));
    expect(withDetails.search('inexistente'), isEmpty);
  });
}
