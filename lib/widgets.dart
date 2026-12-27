import 'package:flutter/material.dart';
import 'rules.dart';

class StateView extends StatelessWidget {
  const StateView(
      {super.key,
      required this.loading,
      this.error,
      required this.empty,
      required this.child});
  final bool loading, empty;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return Center(child: Text('Алдаа: $error'));
    if (empty) return const Center(child: Text('Ачаа алга'));
    return child;
  }
}

Future<void> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$e')));
  }
}

typedef Field = ({String label, String initial, String? Function(String?) check});

class InputDialog extends StatefulWidget {
  const InputDialog(this.fields, {super.key});
  final List<Field> fields;
  @override
  State<InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<InputDialog> {
  final form = GlobalKey<FormState>();
  late final inputs = [
    for (final f in widget.fields) TextEditingController(text: f.initial)
  ];

  @override
  void dispose() {
    for (final c in inputs) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        content: Form(
          key: form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < inputs.length; i++)
              TextFormField(
                  controller: inputs[i],
                  validator: widget.fields[i].check,
                  decoration:
                      InputDecoration(labelText: widget.fields[i].label)),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Болих')),
          FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(context, [for (final c in inputs) c.text]);
                }
              },
              child: const Text('Хадгалах')),
        ],
      );
}

Future<List<String>?> ask(BuildContext context, List<Field> fields) =>
    showDialog<List<String>>(
        context: context, builder: (c) => InputDialog(fields));

List<Field> cargoFields([String track = '', String description = '']) => [
      (label: 'Трак код', initial: track, check: _track),
      (label: 'Барааны тайлбар', initial: description, check: _required),
    ];
String? _track(String? v) => trackError(v);
String? _required(String? v) => requiredError(v);
