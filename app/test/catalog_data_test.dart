import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el catálogo contiene las 14 partes individuales de la guía', () async {
    final catalog = await Catalog.load(rootBundle);

    expect(catalog.parts, hasLength(14));
    expect(catalog.parts.map((part) => part.code).toSet(), hasLength(14));
    expect(catalog.parts.every((part) => part.details != null), isTrue);
    expect(
      catalog.parts.where(
        (part) => part.details?.reviewStatus == CatalogReviewStatus.approved,
      ),
      hasLength(10),
    );
    expect(
      catalog.parts.where(
        (part) => part.details?.reviewStatus == CatalogReviewStatus.pending,
      ),
      hasLength(4),
    );
    expect(
      catalog.parts.where((part) => part.code == '29110-5-6-1'),
      hasLength(1),
    );
    expect(
      catalog.parts.where((part) => part.code == '29110-5-6-2'),
      hasLength(1),
    );
  });

  test(
    'carga las dos fichas de sistemas aprobadas desde los archivos reales',
    () async {
      final catalog = await Catalog.load(rootBundle);
      final entry = catalog.parts.singleWhere(
        (part) => part.code == '29110-5-6-1',
      );
      final basic = catalog.parts.singleWhere(
        (part) => part.code == '29110-5-6-2',
      );

      expect(entry.details?.edition, contains('TR 2015'));
      expect(
        entry.details?.sourceUrl.toString(),
        'https://www.iso.org/standard/66342.html',
      );
      expect(entry.details?.consultedOn, '2026-12-05');
      expect(entry.details?.access, CatalogAccess.free);
      expect(basic.details?.edition, contains('TR 2014'));
      expect(
        basic.details?.sourceUrl.toString(),
        'https://www.iso.org/standard/63371.html',
      );
      expect(basic.details?.consultedOn, '2026-12-05');
      expect(basic.details?.access, CatalogAccess.free);
      expect(
        basic.details?.updates.single.sourceUrl.path,
        '/standard/86342.html',
      );
      expect(
        basic.details?.updates.single.status,
        CatalogUpdateStatus.replacementInPublication,
      );
      expect(
        catalog.parts.where((part) => part.details != null),
        hasLength(14),
      );
      expect(catalog.search('Pensamiento Sistémico'), contains(basic));
    },
  );

  test('carga las fichas aprobadas de evaluación y servicios', () async {
    final catalog = await Catalog.load(rootBundle);
    final assessment = catalog.parts.singleWhere(
      (part) => part.code == '29110-3-1',
    );
    final services = catalog.parts.singleWhere(
      (part) => part.code == '29110-5-3',
    );

    expect(
      assessment.details?.sourceUrl.toString(),
      'https://www.iso.org/standard/71951.html',
    );
    expect(assessment.details?.access, CatalogAccess.paid);
    expect(
      services.details?.sourceUrl.toString(),
      'https://www.iso.org/standard/69049.html',
    );
    expect(services.details?.access, CatalogAccess.paid);
    expect(catalog.search('Gobernanza'), contains(services));
  });

  test(
    'las nuevas fichas conservan edición, acceso y estado de revisión',
    () async {
      final catalog = await Catalog.load(rootBundle);
      final basic = catalog.parts.singleWhere(
        (part) => part.code == '29110-5-1-2',
      );
      final vocabulary = catalog.parts.singleWhere(
        (part) => part.code == '29110-1-2',
      );

      expect(basic.details?.edition, '2025');
      expect(basic.details?.access, CatalogAccess.free);
      expect(basic.details?.reviewStatus, CatalogReviewStatus.approved);
      expect(
        vocabulary.details?.sourceUrl.toString(),
        'https://www.iso.org/standard/85338.html',
      );
      expect(vocabulary.details?.reviewStatus, CatalogReviewStatus.pending);
      expect(vocabulary.details?.access, CatalogAccess.free);
      expect(vocabulary.details?.verifiedOn, '2026-12-14');
    },
  );

  test('la búsqueda encuentra código y título sin distinguir mayúsculas', () {
    final catalog = Catalog.fromJson('''[
      {"code":"29110-5-1-2","title":"Perfil Básico","group":"Guías"},
      {"code":"29110-3-1","title":"Guía de evaluación","group":"Evaluación y certificación"}
    ]''');

    expect(catalog.search('BÁSICO').single.code, '29110-5-1-2');
    expect(catalog.search('3-1').single.code, '29110-3-1');
  });

  test('el código exacto precede a coincidencias en otros contenidos', () {
    final catalog = Catalog.fromJson('''[
      {"code":"29110-4-1","title":"Relacionada con 29110-5-1-4","group":"Especificaciones"},
      {"code":"29110-5-1-4","title":"Perfil Avanzado","group":"Guías"}
    ]''');
    expect(catalog.search('29110-5-1-4').map((p) => p.code), [
      '29110-5-1-4',
      '29110-4-1',
    ]);
  });
}
