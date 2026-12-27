import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'db.dart';
import 'rules.dart';
import 'state.dart';
import 'theme.dart';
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
      cargo.isEmpty ? <DbRow>[] : await auth.repo.history(widget.id),
    );
  }

  Future<void> run(Future<void> Function() action) async {
    await guard(context, action);
    if (mounted) setState(() => data = load());
  }

  Future<void> edit(DbRow cargo) async {
    final values = await ask(
      context,
      cargoFields('${cargo['track']}', '${cargo['description']}'),
    );
    if (values == null || !mounted) return;
    await run(() => auth.repo.save(user, values[0], values[1], id: widget.id));
  }

  Future<void> remove() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ачааг устгах уу?'),
        content: const Text('Энэ үйлдлийг буцаах боломжгүй.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await guard(context, () async {
      await auth.repo.delete(user, widget.id);
      if (mounted) context.pop();
    });
  }

  Future<void> weigh() async {
    final values = await ask(
      context,
      [(label: 'Жин (кг)', initial: '', check: weightError)],
      title: 'Жин бүртгэх',
    );
    if (values == null || !mounted) return;
    await run(() => auth.repo.weigh(user, widget.id, double.parse(values[0])));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Ачааны дэлгэрэнгүй'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: CargoColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_shipping_outlined,
                    size: 19, color: CargoColors.yellow),
              ),
            ),
          ],
        ),
        body: FutureBuilder<(List<DbRow>, List<DbRow>)>(
          future: data,
          builder: (context, snapshot) {
            final cargo = snapshot.data?.$1 ?? <DbRow>[];
            return StateView(
              loading: snapshot.connectionState != ConnectionState.done,
              error: snapshot.hasError ? snapshot.error.toString() : null,
              empty: cargo.isEmpty,
              child: cargo.isEmpty
                  ? const SizedBox.shrink()
                  : _details(cargo.first, snapshot.data!.$2),
            );
          },
        ),
      );

  Widget _details(DbRow cargo, List<DbRow> history) {
    final status = Status.values[cargo['status'] as int];
    final weight = cargo['weight'] as double?;
    final amount = cargo['price'] as int?;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: CargoColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: CargoColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${cargo['track']}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.4,
                            )),
                  ),
                  _StatusPill(status: status),
                ],
              ),
              const SizedBox(height: 10),
              Text('${cargo['description']}',
                  style: const TextStyle(color: CargoColors.muted)),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 14),
              _InfoLine(
                  icon: Icons.person_outline,
                  label: 'Эзэмшигч',
                  value: '${cargo['name']}'),
              const SizedBox(height: 11),
              _InfoLine(
                  icon: Icons.phone_outlined,
                  label: 'Утас',
                  value: '${cargo['phone']}'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionTitle(title: 'Ачааны явц', icon: Icons.route_rounded),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          decoration: BoxDecoration(
            color: CargoColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: CargoColors.border),
          ),
          child: Column(
            children: [
              for (var index = 0; index < Status.values.length; index++)
                _TimelineStep(
                  status: Status.values[index],
                  complete: index <= status.index,
                  date: _dateForStatus(history, index),
                  last: index == Status.values.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionTitle(title: 'Жин ба төлбөр', icon: Icons.receipt_long_outlined),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: CargoColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: CargoColors.border),
          ),
          child: Column(
            children: [
              _InfoLine(
                  icon: Icons.scale_outlined,
                  label: 'Жин',
                  value: weight == null ? 'Бүртгээгүй' : '${_kg(weight)} кг'),
              const SizedBox(height: 14),
              _InfoLine(
                  icon: Icons.calculate_outlined,
                  label: 'Тариф',
                  value: '$tariff ₮ / кг'),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text('Нийт үнэ',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Text(
                    amount == null ? '—' : '${_money(amount)} ₮',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: CargoColors.yellow,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!user.isAdmin && canEdit(status)) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => edit(cargo),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Засах'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: remove,
                  icon: const Icon(Icons.delete_outline, color: CargoColors.red),
                  label: const Text('Устгах',
                      style: TextStyle(color: CargoColors.red)),
                ),
              ),
            ],
          ),
        ],
        if (user.isAdmin && (canWeigh(status) || status.next != null)) ...[
          const SizedBox(height: 18),
          if (canWeigh(status)) ...[
            OutlinedButton.icon(
              onPressed: weigh,
              icon: const Icon(Icons.scale_outlined),
              label: const Text('Жин бүртгэх'),
            ),
            const SizedBox(height: 10),
          ],
          if (status.next != null)
            FilledButton.icon(
              onPressed: () => run(() => auth.repo.advance(user, widget.id)),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text('${status.label} → ${status.next!.label}'),
            ),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 18, color: CargoColors.yellow),
          const SizedBox(width: 8),
          Text(title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  )),
        ],
      );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 17, color: CargoColors.muted),
          const SizedBox(width: 9),
          Expanded(
            child: Text(label, style: const TextStyle(color: CargoColors.muted)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      );
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.status,
    required this.complete,
    required this.date,
    required this.last,
  });

  final Status status;
  final bool complete;
  final String? date;
  final bool last;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: last ? 48 : 61,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 30,
              child: Column(
                children: [
                  Container(
                    width: 25,
                    height: 25,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: complete ? CargoColors.yellow : CargoColors.surfaceRaised,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: complete ? CargoColors.yellow : CargoColors.border,
                      ),
                    ),
                    child: complete
                        ? const Icon(Icons.check_rounded,
                            size: 16, color: CargoColors.background)
                        : Text('${status.index + 1}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: CargoColors.muted,
                                fontWeight: FontWeight.w700)),
                  ),
                  if (!last)
                    Expanded(
                      child: Center(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          color: complete
                              ? CargoColors.yellow.withAlpha(110)
                              : CargoColors.border,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 3, bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(status.label,
                        style: TextStyle(
                          fontWeight: complete ? FontWeight.w800 : FontWeight.w500,
                          color: complete ? CargoColors.text : CargoColors.muted,
                        )),
                    if (date != null) ...[
                      const SizedBox(height: 3),
                      Text(date!,
                          style: const TextStyle(
                              fontSize: 12, color: CargoColors.muted)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final Status status;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: CargoColors.yellow.withAlpha(32),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(status.shortLabel,
            style: const TextStyle(
                color: CargoColors.yellow, fontWeight: FontWeight.w800)),
      );
}

String? _dateForStatus(List<DbRow> history, int status) {
  for (final row in history) {
    if (row['status'] == status) return _formatDate('${row['at']}');
  }
  return null;
}

String _formatDate(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  final local = date.toLocal();
  String two(int number) => number.toString().padLeft(2, '0');
  return '${local.year}.${two(local.month)}.${two(local.day)}  ${two(local.hour)}:${two(local.minute)}';
}

String _kg(double value) =>
    value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

String _money(int value) => value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
