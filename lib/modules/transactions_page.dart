import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import 'printer_settings_view.dart';

const _years = [2026, 2027, 2028, 2029, 2030];
const _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

enum TransactionPeriod {
  today('Hari Ini'),
  all('Semua'),
  month('Bulan'),
  year('Tahun');

  const TransactionPeriod(this.label);

  final String label;
}

List<TransactionModel> transactionsInPeriod(
  Iterable<TransactionModel> transactions,
  TransactionPeriod period, {
  required DateTime now,
  int? year,
  int? month,
}) {
  final localNow = now.toLocal();
  final selectedYear = year ?? localNow.year;
  final selectedMonth = month ?? localNow.month;
  return transactions.where((transaction) {
    final date = transaction.createdAt.toLocal();
    return switch (period) {
      TransactionPeriod.today => DateUtils.isSameDay(date, localNow),
      TransactionPeriod.all => true,
      TransactionPeriod.month =>
        date.year == selectedYear && date.month == selectedMonth,
      TransactionPeriod.year => date.year == selectedYear,
    };
  }).toList()..sort((a, b) {
    final byDate = b.createdAt.compareTo(a.createdAt);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  });
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late final AppController _app;
  late final Worker _transactionWorker;
  late final AppLifecycleListener _lifecycleListener;
  Timer? _refreshTimer;
  bool _visible = false;
  TransactionPeriod _period = TransactionPeriod.today;
  int? _year;
  int? _month;

  @override
  void initState() {
    super.initState();
    _app = Get.find<AppController>();
    _transactionWorker = ever<List<TransactionModel>>(
      _app.transactionList,
      (_) => _refresh(),
    );
    _lifecycleListener = AppLifecycleListener(onStateChange: (_) => _refresh());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = Visibility.of(context) && TickerMode.valuesOf(context).enabled;
    _scheduleRefresh();
  }

  void _refresh() {
    if (!mounted) return;
    _scheduleRefresh();
    setState(() {});
  }

  void _scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!_visible ||
        _period != TransactionPeriod.today ||
        lifecycle == AppLifecycleState.hidden ||
        lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.detached) {
      return;
    }

    final now = widget.now().toLocal();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _refreshTimer = Timer(midnight.difference(now), _refresh);
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _transactionWorker.dispose();
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now().toLocal();
    final year = _year ?? now.year.clamp(_years.first, _years.last).toInt();
    final month = _month ?? now.month;
    final source = _app.transactionList;
    final transactions = transactionsInPeriod(
      source,
      _period,
      now: now,
      year: year,
      month: month,
    );
    final total = transactions.fold<double>(0, (sum, t) => sum + t.total);
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: transactions.isEmpty ? 2 : transactions.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildFilters(
                    context,
                    year,
                    month,
                    transactions.length,
                    total,
                  );
                }
                if (transactions.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _period == TransactionPeriod.today
                          ? 'Belum ada transaksi hari ini'
                          : 'Tidak ada transaksi pada periode ini',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                final transaction = transactions[index - 1];
                final date = transaction.createdAt.toLocal();
                final card = _TransactionCard(transaction: transaction);
                if (index > 1 &&
                    DateUtils.isSameDay(
                      date,
                      transactions[index - 2].createdAt.toLocal(),
                    )) {
                  return card;
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                      child: Semantics(
                        header: true,
                        child: Text(
                          '${date.day} ${_monthNames[date.month - 1]} ${date.year}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ),
                    card,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(
    BuildContext context,
    int year,
    int month,
    int count,
    double total,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text('Periode transaksi', style: theme.textTheme.titleMedium),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final period in TransactionPeriod.values)
                ChoiceChip(
                  label: Text(period.label),
                  selected: _period == period,
                  onSelected: (selected) {
                    if (!selected) return;
                    setState(() => _period = period);
                    _scheduleRefresh();
                  },
                ),
            ],
          ),
          if (_period == TransactionPeriod.month ||
              _period == TransactionPeriod.year)
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (_period == TransactionPeriod.month)
                  SizedBox(
                    width: 160,
                    child: DropdownButtonFormField<int>(
                      key: ValueKey(month),
                      decoration: const InputDecoration(
                        labelText: 'Pilih bulan',
                      ),
                      initialValue: month,
                      isExpanded: true,
                      items: [
                        for (var i = 0; i < _monthNames.length; i++)
                          DropdownMenuItem(
                            value: i + 1,
                            child: Text(_monthNames[i]),
                          ),
                      ],
                      onChanged: (value) => setState(() => _month = value),
                    ),
                  ),
                SizedBox(
                  width: 136,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey(year),
                    decoration: const InputDecoration(labelText: 'Pilih tahun'),
                    initialValue: year,
                    isExpanded: true,
                    items: [
                      for (final option in _years)
                        DropdownMenuItem(value: option, child: Text('$option')),
                    ],
                    onChanged: (value) => setState(() => _year = value),
                  ),
                ),
              ],
            ),
          if (_period == TransactionPeriod.today)
            Text(
              'Berganti pukul 00.00. Transaksi sebelumnya tersedia di Semua.',
              style: theme.textTheme.bodySmall,
            ),
          Card(
            color: theme.colorScheme.primaryContainer,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 20,
                runSpacing: 4,
                children: [
                  Text('$count transaksi'),
                  Text('Total penjualan: ${formatCurrency(total)}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final TransactionModel transaction;

  void _openDetails(BuildContext context) {
    final t = transaction;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.invoice),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formatDate(t.createdAt)),
            Text('Kasir: ${t.cashierName}'),
            Text('Pembayaran: ${t.paymentMethod}'),
            const Divider(),
            for (final item in t.items)
              Text('${item.productName} ×${item.quantity}'),
            const Divider(),
            Text('Total ${formatCurrency(t.total)}'),
            Text('Dibayar ${formatCurrency(t.paid)}'),
            if (t.paymentMethod == 'Tunai')
              Text('Kembalian ${formatCurrency(t.change)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.invoice, style: theme.textTheme.titleMedium),
              Text(formatDate(t.createdAt)),
              Text('Kasir: ${t.cashierName}'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(t.paymentMethod),
                    labelStyle: TextStyle(color: colors.onPrimaryContainer),
                    backgroundColor: colors.primaryContainer,
                    side: BorderSide.none,
                  ),
                  Text(
                    formatCurrency(t.total),
                    style: theme.textTheme.titleLarge,
                  ),
                ],
              ),
              PrintReceiptButton(sale: t),
            ],
          ),
        ),
      ),
    );
  }
}
