import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'db.dart';
import 'rules.dart';
import 'state.dart';
import 'widgets.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen(this.id, {super.key});
  final int id;
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final Auth auth = context.read<Auth>();
  late final User user = auth.user!;
  late Future<(List<DbRow>, List<DbRow>)> data = load();

  Future<(List<DbRow>, List<DbRow>)> load() async {
    final cargo = await auth.repo.list(user, id: widget.id);
    return (
      cargo,
      cargo.isEmpty ? <DbRow>[] : await auth.repo.history(widget.id)
    );
  }

  Future<void> run(Future<void> Function() action) async {
    await guard(context, action);
    if (mounted) {
      setState(() {
        data = load();
      });
    }
  }

  Future<void> edit(DbRow c) async {
    final v = await ask(context,
        cargoFields('${c['track']}', '${c['description']}'));
    if (v == null || !mounted) return;
    await run(() => auth.repo.save(user, v[0], v[1], id: widget.id));
  }

  Future<void> remove() async {
    final yes = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(title: const Text('Устгах уу?'), actions: [
              TextButton(
                  onPressed: () => Navigator.pop(d, false),
                  child: const Text('Үгүй')),
              TextButton(
                  onPressed: () => Navigator.pop(d, true),
                  child: const Text('Тийм')),
            ]));
    if (yes != true || !mounted) return;
    await guard(context, () async {
      await auth.repo.delete(user, widget.id);
      if (mounted) context.pop();
    });
  }

  Future<void> weigh() async {
    final v = await ask(
        context, [(label: 'Жин (кг)', initial: '', check: weightError)]);
    if (v == null || !mounted) return;
    await run(() => auth.repo.weigh(user, widget.id, double.parse(v[0])));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Дэлгэрэнгүй')),
        body: FutureBuilder(
          future: data,
          builder: (context, snap) {
            final cargo = snap.data?.$1 ?? [];
            return StateView(
              loading: snap.connectionState != ConnectionState.done,
              error: snap.error?.toString(),
              empty: cargo.isEmpty,
              child: cargo.isEmpty
                  ? const SizedBox()
                  : details(cargo.first, snap.data!.$2),
            );
          },
        ),
      );

  Widget details(DbRow c, List<DbRow> history) {
    final status = Status.values[c['status'] as int];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('${c['track']}', style: Theme.of(context).textTheme.headlineSmall),
      Text('${c['description']}\nЭзэн: ${c['name']} · ${c['phone']}\n'
          'Төлөв: ${status.label}\nЖин: ${c['weight'] ?? '—'} кг\n'
          'Үнэ: ${c['price'] ?? '—'}₮'),
      const Divider(),
      for (final h in history)
        ListTile(
            title: Text(Status.values[h['status'] as int].label),
            subtitle: Text('${h['at']}'.substring(0, 16).replaceFirst('T', ' '))),
      if (!user.isAdmin && canEdit(status)) ...[
        FilledButton(onPressed: () => edit(c), child: const Text('Засах')),
        TextButton(onPressed: remove, child: const Text('Устгах')),
      ],
      if (user.isAdmin && canWeigh(status))
        OutlinedButton(onPressed: weigh, child: const Text('Жин бүртгэх')),
      if (user.isAdmin && status.next != null)
        FilledButton(
            onPressed: () => run(() => auth.repo.advance(user, widget.id)),
            child: Text('Дараагийн төлөв: ${status.next!.label}')),
    ]);
  }
}
