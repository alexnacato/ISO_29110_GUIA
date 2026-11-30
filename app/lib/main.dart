import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guía ISO/IEC 29110',
      home: Scaffold(
        appBar: AppBar(title: const Text('Guía ISO/IEC 29110')),
        body: const Center(child: Text('Catálogo y evaluación en preparación')),
      ),
    );
  }
}
