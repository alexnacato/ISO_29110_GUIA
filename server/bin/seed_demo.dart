import 'dart:io';

import 'package:iso_29110_server/demo_scenario.dart';

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    stderr.writeln(
      'Uso: dart run bin/seed_demo.dart <directorio-demo> <directorio-pdf>',
    );
    exitCode = 64;
    return;
  }
  final created = await prepareDemo(
    Directory(args.first),
    Directory(args.last),
  );
  stdout.writeln(
    created
        ? 'Datos del equipo cargados.'
        : 'La demostración ya está preparada.',
  );
}
