import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';

const _rollingWindow = Duration(hours: 24);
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
  all('Semua'),
  last24Hours('24 Jam Terakhir'),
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
  final cutoff = now.subtract(_rollingWindow);
  return transactions.where((transaction) {
    final date = transaction.createdAt;
    return switch (period) {
      TransactionPeriod.all => true,
      TransactionPeriod.last24Hours =>
        !date.isBefore(cutoff) && !date.isAfter(now),
      TransactionPeriod.month =>
        date.toLocal().year == selectedYear &&
            date.toLocal().month == selectedMonth,
      TransactionPeriod.year => date.toLocal().year == selectedYear,
    };
  }).toList()..sort((a, b) {
    final byDate = b.createdAt.compareTo(a.createdAt);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  });
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late final AppController _app;
  late final Worker _transactionWorker;
  late final AppLifecycleListener _lifecycleListener;
  Timer? _refreshTimer;
  bool _visible = false;
  TransactionPeriod _period = TransactionPeriod.all;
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
        _period != TransactionPeriod.last24Hours ||
        lifecycle == AppLifecycleState.hidden ||
        lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.detached) {
      return;
    }

    final now = DateTime.now();
    Duration? nextChange;
    for (final transaction in _app.transactionList) {
      final date = transaction.createdAt;
      final transition = date.isAfter(now) ? date : date.add(_rollingWindow);
      final delay = transition.difference(now);
      if (delay >= Duration.zero &&
          (nextChange == null || delay < nextChange)) {
        nextChange = delay;
      }
    }
    if (nextChange != null) {
      // Expiry is inclusive, so refresh just after the boundary.
      final milliseconds = nextChange.inMilliseconds + 1;
      _refreshTimer = Timer(
        milliseconds > _rollingWindow.inMilliseconds
            ? _rollingWindow
            : Duration(milliseconds: milliseconds),
        _refresh,
      );
    }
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
    final now = DateTime.now();
    final year = _year ?? now.year;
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
                    source,
                    year,
                    month,
                    now.year,
                    transactions.length,
                    total,
                  );
                }
                if (transactions.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      source.isEmpty
                          ? 'Belum ada transaksi'
                          : 'Tidak ada transaksi pada periode ini',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return _TransactionCard(transaction: transactions[index - 1]);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(
    BuildContext context,
    List<TransactionModel> source,
    int year,
    int month,
    int currentYear,
    int count,
    double total,
  ) {
    final theme = Theme.of(context);
    final years = {
      year,
      currentYear,
      if (_period == TransactionPeriod.month ||
          _period == TransactionPeriod.year)
        for (final t in source) t.createdAt.toLocal().year,
    }.toList()..sort((a, b) => b.compareTo(a));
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
                    decoration: const InputDecoration(labelText: 'Pilih tahun'),
                    initialValue: year,
                    isExpanded: true,
                    items: [
                      for (final option in years)
                        DropdownMenuItem(value: option, child: Text('$option')),
                    ],
                    onChanged: (value) => setState(() => _year = value),
                  ),
                ),
              ],
            ),
          if (_period == TransactionPeriod.last24Hours)
            Text(
              'Transaksi yang lebih lama tetap tersedia di Semua.',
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
            ],
          ),
        ),
      ),
    );
  }
}
