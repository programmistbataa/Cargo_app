import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'rules.dart';
import 'state.dart';
import 'widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';
  Status? filter;

  Future<void> add(CargoList list) async {
    final v = await ask(context, cargoFields());
    if (v == null || !mounted) return;
    await guard(context, () => list.repo.save(list.user, v[0], v[1]));
    await list.load();
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<CargoList>();
    final admin = list.user.isAdmin;
    final q = query.trim().toUpperCase();
    final shown = list.items
        .where((c) =>
            (filter == null || c['status'] == filter!.index) &&
            ('${c['track']}'.contains(q) || '${c['phone']}'.contains(q)))
        .toList();
    final due = list.items
        .where((c) => c['status'] != Status.delivered.index)
        .fold(0, (sum, c) => sum + (c['price'] as int? ?? 0));
    int count(Status s) =>
        list.items.where((c) => c['status'] == s.index).length;

    return Scaffold(
      appBar: AppBar(title: Text(admin ? 'Админ' : 'Миний ачаа'), actions: [
        IconButton(
            tooltip: 'Гарах',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<Auth>().logout()),
      ]),
      floatingActionButton: admin
          ? null
          : FloatingActionButton(
              onPressed: () => add(list), child: const Icon(Icons.add)),
      body: Column(children: [
        if (!admin)
          ListTile(title: Text('Олгогдоогүй ачааны төлбөр: $due₮')),
        if (admin) ...[
          TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Трак код эсвэл утас')),
          Wrap(spacing: 8, children: [
            for (final s in Status.values)
              FilterChip(
                  label: Text('${s.label} (${count(s)})'),
                  selected: filter == s,
                  onSelected: (on) => setState(() => filter = on ? s : null)),
          ]),
        ],
        Expanded(
          child: StateView(
            loading: list.loading,
            error: list.error,
            empty: shown.isEmpty,
            child: ListView.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final c = shown[i];
                return ListTile(
                  title: Text('${c['track']}'),
                  subtitle: Text([
                    Status.values[c['status'] as int].label,
                    if (admin) '${c['name']} · ${c['phone']}',
                  ].join('\n')),
                  trailing:
                      Text(c['price'] == null ? '—' : '${c['price']}₮'),
                  onTap: () async {
                    await context.push(
                        '${admin ? '/admin' : '/user'}/cargo/${c['id']}');
                    await list.load();
                  },
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}
