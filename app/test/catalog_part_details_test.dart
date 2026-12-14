import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/catalog/catalog_part_page.dart';

void main() {
  final detailsJson = <String, dynamic>{
    'edition': '2020',
    'introduction': 'Introducción sustentada en la fuente.',
    'purpose': 'Guiar la evaluación.',
    'audience': 'Evaluadores.',
    'profiles': 'Aplicable a perfiles de software.',
    'content': 'Resumen del contenido consultado.',
    'relationships': 'Se relaciona con la parte 4-1.',
    'citation': 'ISO/IEC. (2020). Título. ISO.',
    'sourceUrl': 'https://www.iso.org/standard/71951.html',
    'consultedOn': '2026-12-05',
    'access': 'paid',
  };

  testWidgets('la ficha revisada muestra campos y abre la fuente oficial', (
    tester,
  ) async {
    final details = CatalogPartDetails.fromJson(detailsJson);
    final catalog = Catalog.fromJson(
      '[{"code":"29110-3-1","title":"Guía de evaluación","group":"Evaluación"}]',
      detailsByCode: {'29110-3-1': details},
    );
    Uri? openedUrl;
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogPartPage(
          part: catalog.parts.single,
          openUrl: (uri) async {
            openedUrl = uri;
            return true;
          },
        ),
      ),
    );

    expect(find.text('Guía de evaluación'), findsOneWidget);
    expect(find.text('2020'), findsOneWidget);
    expect(find.text('Introducción sustentada en la fuente.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Consultar edición de pago'),
      250,
    );
    await tester.tap(find.text('Consultar edición de pago'));
    await tester.pump();
    expect(openedUrl, Uri.parse('https://www.iso.org/standard/71951.html'));
  });

  testWidgets('una ficha pendiente no ofrece un enlace sin revisar', (
    tester,
  ) async {
    const part = CatalogPart(
      code: '29110-1-1',
      title: 'Visión general',
      group: 'Visión general',
    );
    await tester.pumpWidget(
      const MaterialApp(home: CatalogPartPage(part: part)),
    );

    expect(find.textContaining('Ficha en revisión.'), findsOneWidget);
    expect(find.text('Consultar edición de pago'), findsNothing);
  });

  testWidgets('la estructura pública muestra el conteo por apartado', (
    tester,
  ) async {
    final details = CatalogPartDetails.fromJson(detailsJson);
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          MaterialApp(
            home: CatalogPartPage(
              part: CatalogPart(
                code: '29110-3-1',
                title: 'Guía de evaluación',
                group: 'Evaluación',
                details: details,
              ),
            ),
          ),
        );
        final button = find.text('Consultar estructura de la lista');
        await tester.scrollUntilVisible(button, 250);
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(find.text('5 preguntas en total'), findsOneWidget);
        expect(find.text('Contexto · 2'), findsOneWidget);
        expect(find.text('Perfil · 1'), findsOneWidget);
        expect(find.text('Familia · 2'), findsOneWidget);
        expect(find.textContaining('preliminar'), findsNothing);
      },
      () => MockClient((request) async {
        expect(request.url.path, '/api/library/checklists/29110-3-1');
        return http.Response(
          '{"version":"preliminar-original-v3","reviewed":false,'
          '"itemCount":5,"sections":{"Contexto":2,"Perfil":1,"Familia":2}}',
          200,
        );
      }),
    );
  });

  testWidgets('distingue el reemplazo anunciado de la edición publicada', (
    tester,
  ) async {
    final details = CatalogPartDetails.fromJson({
      ...detailsJson,
      'edition': 'TR 2018',
      'sourceUrl': 'https://www.iso.org/standard/72898.html',
      'updates': [
        {
          'status': 'replacementInPublication',
          'title': 'Proyecto ISO/IEC 29110-5-1-4',
          'note': 'El acceso del reemplazo todavía no está confirmado.',
          'sourceUrl': 'https://www.iso.org/standard/86299.html',
        },
      ],
    });
    Uri? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: CatalogPartPage(
          part: CatalogPart(
            code: '29110-5-1-4',
            title: 'Perfil Avanzado',
            group: 'Guías',
            details: details,
          ),
          openUrl: (uri) async {
            opened = uri;
            return true;
          },
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Consultar edición de pago'),
      250,
    );
    await tester.tap(find.text('Consultar edición de pago'));
    await tester.pump();
    expect(opened.toString(), 'https://www.iso.org/standard/72898.html');
    await tester.scrollUntilVisible(
      find.text('Consultar proyecto en ISO'),
      250,
    );
    await tester.tap(find.text('Consultar proyecto en ISO'));
    await tester.pump();
    expect(opened.toString(), 'https://www.iso.org/standard/86299.html');
  });

  testWidgets('una ficha cargada pendiente muestra su aviso de revisión', (
    tester,
  ) async {
    final details = CatalogPartDetails.fromJson({
      ...detailsJson,
      'reviewStatus': 'pending',
      'audience': '',
      'relationships': '',
    });
    final catalog = Catalog.fromJson(
      '[{"code":"29110-1-1","title":"Visión general","group":"Visión general"}]',
      detailsByCode: {'29110-1-1': details},
    );
    await tester.pumpWidget(
      MaterialApp(home: CatalogPartPage(part: catalog.parts.single)),
    );

    expect(find.textContaining('Ficha en revisión editorial.'), findsOneWidget);
    expect(find.text('De pago'), findsOneWidget);
    expect(find.text('Introducción sustentada en la fuente.'), findsOneWidget);
    expect(find.text('Audiencia'), findsNothing);
  });

  test('rechaza fichas sin fuente HTTPS o tipo de acceso válido', () {
    expect(
      () => CatalogPartDetails.fromJson({
        ...detailsJson,
        'sourceUrl': 'http://www.iso.org/standard/71951.html',
      }),
      throwsFormatException,
    );
    expect(
      () => CatalogPartDetails.fromJson({...detailsJson, 'access': 'unknown'}),
      throwsFormatException,
    );
  });

  test('carga una ficha revisada desde su archivo individual', () async {
    final bundle = _MemoryAssetBundle({
      'assets/catalog.json': '[{"code":"29110-3-1","title":"Guía de evaluación","group":"Evaluación"}]',
      'assets/parts/index.json': '["29110-3-1.json"]',
      'assets/parts/29110-3-1.json': jsonEncode({
        ...detailsJson,
        'code': '29110-3-1',
      }),
    });

    final catalog = await Catalog.load(bundle);

    expect(catalog.parts.single.details?.access, CatalogAccess.paid);
    expect(
      catalog.parts.single.details?.sourceUrl,
      Uri.parse('https://www.iso.org/standard/71951.html'),
    );
  });
}

class _MemoryAssetBundle extends CachingAssetBundle {
  _MemoryAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final content = assets[key];
    if (content == null) throw FlutterError('No existe $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(content)));
  }
}
