import 'package:flutter/material.dart';

class ContentField {
  const ContentField(this.key, this.label, {this.lines = 1, this.choices});

  final String key;
  final String label;
  final int lines;
  final Map<String, String>? choices;
}

class ContentFormDialog extends StatefulWidget {
  const ContentFormDialog({
    required this.title,
    required this.fields,
    this.initial = const {},
    super.key,
  });

  final String title;
  final List<ContentField> fields;
  final Map<String, Object?> initial;

  @override
  State<ContentFormDialog> createState() => _ContentFormDialogState();
}

class _ContentFormDialogState extends State<ContentFormDialog> {
  late final controllers = {
    for (final field in widget.fields)
      field.key: TextEditingController(
        text: '${widget.initial[field.key] ?? ''}',
      ),
  };
  late final choices = {
    for (final field in widget.fields)
      if (field.choices != null)
        field.key: '${widget.initial[field.key] ?? field.choices!.keys.first}',
  };
  late bool active = widget.initial['active'] != false;
  String? error;

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final result = <String, Object?>{'active': active};
    for (final field in widget.fields) {
      final value = field.choices == null
          ? controllers[field.key]!.text.trim()
          : choices[field.key]!;
      if (value.isEmpty) {
        setState(() => error = 'Completa todos los campos obligatorios.');
        return;
      }
      if (const {'familyId', 'sortOrder'}.contains(field.key)) {
        final number = int.tryParse(value);
        if (number == null || number < 0) {
          setState(
            () => error = 'El identificador y el orden deben ser números.',
          );
          return;
        }
        result[field.key] = number;
      } else {
        result[field.key] = value;
      }
    }
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            for (final field in widget.fields)
              if (field.choices case final options?)
                DropdownButtonFormField<String>(
                  initialValue: choices[field.key],
                  decoration: InputDecoration(labelText: field.label),
                  items: [
                    for (final option in options.entries)
                      DropdownMenuItem(
                        value: option.key,
                        child: Text(option.value),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => choices[field.key] = value);
                    }
                  },
                )
              else
                TextField(
                  controller: controllers[field.key],
                  maxLines: field.lines,
                  keyboardType:
                      const {'familyId', 'sortOrder'}.contains(field.key)
                      ? TextInputType.number
                      : field.lines > 1
                      ? TextInputType.multiline
                      : TextInputType.text,
                  decoration: InputDecoration(labelText: field.label),
                ),
            SwitchListTile(
              title: const Text('Activo'),
              value: active,
              onChanged: (value) => setState(() => active = value),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Guardar')),
    ],
  );
}
