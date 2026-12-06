import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog/catalog.dart';
import 'catalog/catalog_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final catalog = await Catalog.load(rootBundle);
  runApp(MainApp(catalog: catalog));
}

class MainApp extends StatelessWidget {
  const MainApp({required this.catalog, super.key});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Guía ISO/IEC 29110',
    theme: ThemeData(useMaterial3: true),
    home: CatalogPage(catalog: catalog),
  );
}
