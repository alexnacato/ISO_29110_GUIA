import 'dart:io';

import 'package:iso_29110_server/evaluation_store.dart';
import 'package:iso_29110_server/initial_checklists.dart';
import 'package:iso_29110_server/server_app.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.length > 2) {
    stderr.writeln(
      'Uso: dart run bin/serve.dart <ruta-a-datos.sqlite> '
      '[ruta-a-app/build/web]',
    );
    exitCode = 64;
    return;
  }
  final port = int.tryParse(Platform.environment['ISO29110_PORT'] ?? '8080');
  if (port == null || port < 1 || port > 65535) {
    stderr.writeln('ISO29110_PORT debe estar entre 1 y 65535.');
    exitCode = 64;
    return;
  }
  final secureCookies =
      Platform.environment['ISO29110_SECURE_COOKIES'] == 'true';
  final bindAddressText =
      Platform.environment['ISO29110_BIND_ADDRESS'] ?? '127.0.0.1';
  final bindAddress = InternetAddress.tryParse(bindAddressText);
  if (bindAddress == null) {
    stderr.writeln('ISO29110_BIND_ADDRESS debe ser una dirección IP válida.');
    exitCode = 64;
    return;
  }
  final webRoot = args.length == 2 ? args[1] : null;
  if (webRoot != null &&
      !File('$webRoot${Platform.pathSeparator}index.html').existsSync()) {
    stderr.writeln('No existe index.html en la compilación web indicada.');
    exitCode = 64;
    return;
  }
  final store = EvaluationStore.open(args.first);
  try {
    installInitialChecklists(store);
    final server = await shelf_io.serve(
      createServerApp(store, secureCookies: secureCookies, webRoot: webRoot),
      bindAddress,
      port,
    );
    stdout.writeln('Servicio ISO 29110: http://127.0.0.1:${server.port}');
    stdout.writeln('Para cerrar, presiona Ctrl+C.');
  } catch (_) {
    store.close();
    rethrow;
  }
}
