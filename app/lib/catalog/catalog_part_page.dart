import 'package:flutter/material.dart';

import 'catalog.dart';

class CatalogPartPage extends StatelessWidget {
  const CatalogPartPage({required this.part, super.key});

  final CatalogPart part;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('ISO/IEC ${part.code}')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(part.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(part.group),
          const SizedBox(height: 24),
          const Text('Información detallada en preparación.'),
        ],
      ),
    ),
  );
}
