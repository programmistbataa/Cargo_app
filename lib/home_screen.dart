import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'db.dart';
import 'rules.dart';
import 'state.dart';
import 'theme.dart';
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
    final values = await ask(context, cargoFields());
    if (values == null || !mounted) return;
    await guard(context, () => list.repo.save(list.user, values[0], values[1]));
    await list.load();
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<CargoList>();
    final admin = list.user.isAdmin;
    final normalizedQuery = query.trim().toUpperCase();
    final shown = list.items.where((cargo) {
      final matchesStatus = filter == null || cargo['status'] == filter!.index;
      final matchesQuery = '${cargo['track']}'.toUpperCase().contains(
                normalizedQuery,
              ) ||
          '${cargo['phone']}'.contains(query.trim());
      return matchesStatus && matchesQuery;
    }).toList();
    final due = list.items
        .where((cargo) => cargo['status'] != Status.delivered.index)
        .fold<int>(0, (sum, cargo) => sum + (cargo['price'] as int? ?? 0));
    int count(Status status) =>
        list.items.where((cargo) => cargo['status'] == status.index).length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: CargoColors.yellow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.inventory_2_rounded,
                  size: 21, color: CargoColors.background),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CARGO',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        )),
                Text(admin ? 'АДМИНЫ УДИРДЛАГА' : list.user.name,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CargoColors.muted,
                          letterSpacing: 0.4,
                        )),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Гарах',
            onPressed: () => context.read<Auth>().logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: admin
          ? null
          : FloatingActionButton.extended(
              onPressed: () => add(list),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ачаа бүртгүүлэх'),
            ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!admin) _paymentCard(due),
            if (admin) _adminStats(count),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: admin
                      ? 'Трак код эсвэл утсаар хайх'
                      : 'Трак кодоор хайх',
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Арилгах',
                          onPressed: () => setState(() => query = ''),
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            if (admin) _statusFilters(count),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  Text(admin ? 'Бүх ачаа' : 'Миний ачаанууд',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          )),
                  const Spacer(),
                  Text('${shown.length} ачаа',
                      style: const TextStyle(color: CargoColors.muted)),
                ],
              ),
            ),
            Expanded(
              child: StateView(
                loading: list.loading,
                error: list.error,
                empty: shown.isEmpty,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 104),
                  itemCount: shown.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final cargo = shown[index];
                    return _CargoCard(
                      cargo: cargo,
                      admin: admin,
                      onTap: () async {
                        await context.push(
                          '${admin ? '/admin' : '/user'}/cargo/${cargo['id']}',
                        );
                        if (context.mounted) await list.load();
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentCard(int amount) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: CargoColors.yellow,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Төлөгдөөгүй төлбөр',
                        style: TextStyle(
                            color: CargoColors.background,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    Text('${_money(amount)} ₮',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: CargoColors.background,
                              fontWeight: FontWeight.w900,
                            )),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: CargoColors.background.withAlpha(26),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.account_balance_wallet_outlined,
                    color: CargoColors.background),
              ),
            ],
          ),
        ),
      );

  Widget _adminStats(int Function(Status) count) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: Status.values.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 9,
            mainAxisSpacing: 9,
            // Keep enough height for the status label and count on narrow screens.
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final status = Status.values[index];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: CargoColors.surface,
                border: Border.all(color: CargoColors.border),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(status.shortLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: CargoColors.muted, fontSize: 11)),
                  const SizedBox(height: 3),
                  Text('${count(status)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: CargoColors.yellow,
                            fontWeight: FontWeight.w900,
                          )),
                ],
              ),
            );
          },
        ),
      );

  Widget _statusFilters(int Function(Status) count) => SizedBox(
        height: 42,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: const Text('Бүгд'),
                selected: filter == null,
                onSelected: (_) => setState(() => filter = null),
              ),
            ),
            for (final status in Status.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text('${status.shortLabel} ${count(status)}'),
                  selected: filter == status,
                  onSelected: (selected) => setState(
                    () => filter = selected ? status : null,
                  ),
                ),
              ),
          ],
        ),
      );
}

class _CargoCard extends StatelessWidget {
  const _CargoCard({
    required this.cargo,
    required this.admin,
    required this.onTap,
  });

  final DbRow cargo;
  final bool admin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = Status.values[cargo['status'] as int];
    return Material(
      color: CargoColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CargoColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${cargo['track']}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.3,
                            )),
                  ),
                  _StatusTag(status: status),
                ],
              ),
              if (admin) ...[
                const SizedBox(height: 7),
                Text('${cargo['name']} · ${cargo['phone']}',
                    style: const TextStyle(
                        color: CargoColors.muted, fontSize: 12)),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.inventory_2_outlined,
                      size: 15, color: CargoColors.muted),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text('${cargo['description']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: CargoColors.muted)),
                  ),
                  Text(
                    cargo['price'] == null
                        ? 'Үнэ тооцоогүй'
                        : '${_money(cargo['price'] as int)} ₮',
                    style: const TextStyle(
                        color: CargoColors.yellow,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded,
                      color: CargoColors.muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.status});
  final Status status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      Status.registered => CargoColors.yellow,
      Status.warehouse => const Color(0xFF5BBDE0),
      Status.transit => const Color(0xFFFFA94D),
      Status.arrived => CargoColors.green,
      Status.delivered => CargoColors.muted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(33),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status.shortLabel,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

String _money(int value) => value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
