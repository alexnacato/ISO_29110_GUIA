import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iso_29110_guia/catalog/catalog.dart';
import 'package:iso_29110_guia/evaluation/evaluation_client.dart';
import 'package:iso_29110_guia/reports/report_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = [
    const CatalogPart(
      code: '29110-5-1-2',
      title: 'Guía del Perfil Básico',
      group: 'Guías',
    ),
  ];

  test('genera PDF de evaluación con los datos del tablero', () async {
    final requested = <String>[];
    final client = _client(requested);
    final report =
        await ReportService(
          client,
          now: () => DateTime.utc(2026, 12, 7, 14, 30),
        ).evaluationPdf(
          evaluationId: 5,
          generatedBy: 'Alexander',
          catalogParts: catalog,
        );
    expect(report.fileName, 'reporte-equipo-demo-29110-5-1-2-2026-12-07.pdf');
    expect(utf8.decode(report.bytes.sublist(0, 8)), startsWith('%PDF-'));
    expect(report.bytes.length, greaterThan(1000));
    expect(requested.toSet(), {
      '/api/evaluations/5',
      '/api/evaluations/5/score',
      '/api/evaluations/5/improvements',
      '/api/organizations/1',
    });
    if (const bool.fromEnvironment('REPORT_PREVIEW')) {
      await File('build/report-evaluacion-preview.pdf')
          .writeAsBytes(report.bytes);
    }
    client.close();
  });

  test('genera PDF consolidado con el promedio del mismo endpoint', () async {
    final requested = <String>[];
    final client = _client(requested);
    final report =
        await ReportService(
          client,
          now: () => DateTime.utc(2026, 12, 7, 14, 30),
        ).organizationPdf(
          organizationId: 1,
          generatedBy: 'Alexander',
          catalogParts: catalog,
        );
    expect(report.fileName, 'reporte-equipo-demo-consolidado-2026-12-07.pdf');
    expect(utf8.decode(report.bytes.sublist(0, 8)), startsWith('%PDF-'));
    expect(requested.toSet(), {
      '/api/organizations/1',
      '/api/organizations/1/score',
    });
    if (const bool.fromEnvironment('REPORT_PREVIEW')) {
      await File('build/report-consolidado-preview.pdf')
          .writeAsBytes(report.bytes);
    }
    client.close();
  });
}

EvaluationClient _client(List<String> requested) => EvaluationClient(
  client: MockClient((request) async {
    expect(request.method, 'GET');
    requested.add(request.url.path);
    final body = switch (request.url.path) {
      '/api/evaluations/5' => {
        'id': 5,
        'organizationId': 1,
        'partCode': '29110-5-1-2',
        'evaluator': 'Alexander',
        'createdAt': '2026-12-06T12:00:00Z',
        'status': 'in_progress',
      },
      '/api/organizations/1' => {
        'id': 1,
        'name': 'Equipo Demo',
        'peopleCount': 4,
        'targetProfile': 'Básico',
      },
      '/api/evaluations/5/score' => {
        'score': {
          'percent': 75.0,
          'state': 'progressing',
          'pending': 0,
          'gaps': 1,
          'missingEvidence': 0,
        },
        'processes': {
          'GP': {
            'percent': 75.0,
            'state': 'progressing',
            'pending': 0,
            'gaps': 1,
          },
        },
        'notice': 'Los estados son una convención académica.',
      },
      '/api/evaluations/5/improvements' => {
        'gaps': [
          {
            'itemId': 3,
            'code': 'GP.1',
            'process': 'GP',
            'question': '¿Existe un plan?',
            'expectedEvidence': 'Plan',
            'value': 'P',
            'observation': 'Falta firma',
            'responsible': 'Gestor',
            'action': {
              'description': 'Solicitar firma',
              'owner': 'Gestor',
              'dueAt': '2026-12-10',
            },
          },
        ],
      },
      '/api/organizations/1/score' => {
        'averagePercent': 75.0,
        'includedNorms': 1,
        'gaps': 1,
        'latest': [
          {
            'evaluationId': 5,
            'partCode': '29110-5-1-2',
            'createdAt': '2026-12-06T12:00:00Z',
            'score': {
              'percent': 75.0,
              'state': 'progressing',
              'pending': 0,
              'gaps': 1,
            },
          },
        ],
        'notice': 'Los estados son una convención académica.',
      },
      _ => null,
    };
    return body == null
        ? http.Response('No encontrado', 404)
        : http.Response(jsonEncode(body), 200);
  }),
  baseUri: Uri.parse('http://localhost/'),
);
