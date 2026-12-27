import 'package:flutter/material.dart';
import 'rules.dart';
import 'theme.dart';

class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.loading,
    this.error,
    required this.empty,
    required this.child,
  });

  final bool loading;
  final bool empty;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: CargoColors.yellow),
      );
    }
    if (error != null) {
      return _StateMessage(
        icon: Icons.cloud_off_rounded,
        title: 'Өгөгдөл ачаалж чадсангүй',
        detail: error!,
      );
    }
    if (empty) {
      return const _StateMessage(
        icon: Icons.inventory_2_outlined,
        title: 'Одоогоор ачаа алга',
        detail: 'Шинэ ачаа бүртгэхэд энд харагдана.',
      );
    }
    return child;
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42, color: CargoColors.yellow),
              const SizedBox(height: 14),
              Text(title,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(detail,
                  style: const TextStyle(color: CargoColors.muted),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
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

typedef Field = ({
  String label,
  String initial,
  String? Function(String?) check,
});

class InputDialog extends StatefulWidget {
  const InputDialog(this.fields, {super.key, this.title = 'Ачааны мэдээлэл'});
  final List<Field> fields;
  final String title;

  @override
  State<InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<InputDialog> {
  final form = GlobalKey<FormState>();
  late final inputs = [
    for (final field in widget.fields)
      TextEditingController(text: field.initial),
  ];

  @override
  void dispose() {
    for (final input in inputs) {
      input.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: CargoColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.title,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 18),
                for (var i = 0; i < inputs.length; i++) ...[
                  TextFormField(
                    controller: inputs[i],
                    validator: widget.fields[i].check,
                    decoration:
                        InputDecoration(labelText: widget.fields[i].label),
                  ),
                  if (i != inputs.length - 1) const SizedBox(height: 12),
                ],
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Болих'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          if (form.currentState!.validate()) {
                            Navigator.pop(context,
                                [for (final input in inputs) input.text]);
                          }
                        },
                        child: const Text('Хадгалах'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}

Future<List<String>?> ask(
  BuildContext context,
  List<Field> fields, {
  String title = 'Ачааны мэдээлэл',
}) =>
    showDialog<List<String>>(
      context: context,
      builder: (context) => InputDialog(fields, title: title),
    );

List<Field> cargoFields([String track = '', String description = '']) => [
      (label: 'Трак код', initial: track, check: trackError),
      (label: 'Барааны тайлбар', initial: description, check: requiredError),
    ];
