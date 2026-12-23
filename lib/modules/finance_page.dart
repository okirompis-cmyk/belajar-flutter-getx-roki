import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../app/routes/app_routes.dart';
import '../core/constants/rochis_palette.dart';
import '../core/services/notification_service.dart';
import '../core/utils/formatters.dart';
import '../data/models/finance_summary.dart';
import '../data/models/models.dart';

const _green = Color(0xFF17613E);
const _mint = Color(0xFFE9F5ED);
const _weekdays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  FinancePeriod _period = FinancePeriod.today;
  DateTime? _end;
  Set<String> _methods = {};
  bool _exporting = false;

  Future<void> _pickDate(DateTime end, DateTime first, DateTime today) async {
    final date = await showDatePicker(
      context: context,
      locale: const Locale('id'),
      initialDate: end,
      firstDate: first,
      lastDate: today,
      helpText: 'Pilih tanggal pendapatan',
    );
    if (mounted && date != null) {
      setState(() {
        _period = FinancePeriod.custom;
        _end = date;
      });
    }
  }

  void _shift(DateTime end, DateTime today, int days) {
    final next = DateTime(end.year, end.month, end.day + days);
    setState(() {
      _end = next == today ? null : next;
      if (_period == FinancePeriod.today || _period == FinancePeriod.custom) {
        _period = next == today ? FinancePeriod.today : FinancePeriod.custom;
      }
    });
  }

  Future<void> _filter(List<String> channels) async {
    final draft = {..._methods};
    final selected = await showDialog<Set<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Filter aktivitas'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(draft.isEmpty ? 'Semua pembayaran' : 'Metode pembayaran'),
                for (final channel in channels)
                  CheckboxListTile(
                    title: Text(channel),
                    value: draft.contains(channel),
                    activeColor: _green,
                    onChanged: (checked) => update(() {
                      if (checked == true) {
                        draft.add(channel);
                      } else {
                        draft.remove(channel);
                      }
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, draft),
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
    if (mounted && selected != null) setState(() => _methods = selected);
  }

  Future<void> _download(List<TransactionModel> sales, DateTime end) async {
    setState(() => _exporting = true);
    try {
      final saved = await FilePicker.saveFile(
        fileName: 'ROCHIS-pendapatan-${_date(end).replaceAll('/', '-')}.csv',
        dialogTitle: 'Simpan aktivitas ROCHIS',
        mimeType: 'text/csv',
        bytes: Uint8List.fromList(utf8.encode(financeCsv(sales))),
      );
      if (mounted && saved != null) {
        notifyWithSnackBar(context, 'Aktivitas ROCHIS disimpan sebagai CSV.');
      }
    } catch (_) {
      if (mounted) {
        notifyWithSnackBar(context, 'CSV tidak dapat disimpan. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Keuangan'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: _Merchant()),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Obx(() {
            final sales = app.transactionList.toList();
            final today = financeDay(DateTime.now());
            final end = _end == null || _end!.isAfter(today) ? today : _end!;
            final first = sales.fold(DateTime(today.year - 5), (first, sale) {
              final date = financeDay(sale.createdAt);
              return date.isBefore(first) ? date : first;
            });
            final start = _period.start(end);
            final summary = FinanceSummary(sales, start, end);
            final channels = [...FinanceSummary.channels, 'Lainnya'];
            final activities = _methods.isEmpty
                ? summary.sales
                : summary.sales
                      .where(
                        (sale) =>
                            _methods.contains(FinanceSummary.channel(sale)),
                      )
                      .toList();
            final width = constraints.maxWidth;
            final gutter = width > 720 ? (width - 720) / 2 + 16 : 16.0;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 8),
                  sliver: SliverList.list(
                    children: [
                      Text(
                        'Pendapatan',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: _green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pendapatan usaha',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _ChipRow(
                        children: [
                          for (final period in FinancePeriod.values)
                            _chip(
                              period.label,
                              _period == period,
                              () {
                                if (period == FinancePeriod.custom) {
                                  _pickDate(end, first, today);
                                } else {
                                  setState(() {
                                    _period = period;
                                    _end = null;
                                  });
                                }
                              },
                              icon: period == FinancePeriod.custom
                                  ? Icons.calendar_month_outlined
                                  : null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Panel(
                        child: Row(
                          children: [
                            IconButton(
                              color: rochisRed,
                              tooltip: 'Hari sebelumnya',
                              onPressed: end.isAfter(first)
                                  ? () => _shift(end, today, -1)
                                  : null,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Expanded(
                              child: TextButton(
                                onPressed: () => _pickDate(end, first, today),
                                style: TextButton.styleFrom(
                                  foregroundColor: _green,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 6,
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 17,
                                      color: rochisRed,
                                    ),
                                    Text(
                                      '${_weekdays[end.weekday - 1]} / ${_date(end)}',
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              color: rochisRed,
                              tooltip: 'Hari berikutnya',
                              onPressed: end.isBefore(today)
                                  ? () => _shift(end, today, 1)
                                  : null,
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                      ),
                      if (start != end)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${_date(start)} – ${_date(end)}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      const SizedBox(height: 12),
                      _IncomeDetails(summary: summary),
                      const SizedBox(height: 24),
                      Text(
                        'Aktivitas terakhir',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _ChipRow(
                        children: [
                          _chip(
                            'Semua',
                            _methods.isEmpty,
                            () => setState(() => _methods = {}),
                          ),
                          for (final channel in channels)
                            _chip(
                              channel,
                              _methods.contains(channel),
                              () => setState(() => _methods = {channel}),
                            ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _filter(channels),
                            icon: const Icon(Icons.tune),
                            label: Text(
                              _methods.isEmpty
                                  ? 'Filter'
                                  : 'Filter (${_methods.length})',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: activities.isEmpty || _exporting
                                ? null
                                : () => _download(activities, end),
                            icon: const Icon(Icons.download_outlined),
                            label: Text(_exporting ? 'Menyimpan…' : 'Download'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${activities.length} transaksi',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
                  sliver: activities.isEmpty
                      ? const SliverToBoxAdapter(
                          child: _Panel(
                            child: Center(
                              child: Text(
                                'Tidak ada pemasukan untuk filter ini.',
                              ),
                            ),
                          ),
                        )
                      : SliverList.separated(
                          itemCount: activities.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) =>
                              _Activity(sale: activities[index]),
                        ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

Widget _chip(
  String label,
  bool selected,
  VoidCallback onPressed, {
  IconData? icon,
}) => ChoiceChip(
  label: Text(label),
  avatar: icon == null ? null : Icon(icon, size: 17, color: _green),
  selected: selected,
  showCheckmark: false,
  selectedColor: _mint,
  backgroundColor: Colors.white,
  labelStyle: selected
      ? const TextStyle(color: _green, fontWeight: FontWeight.w700)
      : null,
  shape: const StadiumBorder(),
  side: BorderSide(color: selected ? _green : const Color(0xFFDDE5DF)),
  onSelected: (_) => onPressed(),
);

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: 8, children: children),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE4EAE4)),
    ),
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  );
}

class _IncomeDetails extends StatelessWidget {
  const _IncomeDetails({required this.summary});
  final FinanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pendapatan bersih', style: theme.textTheme.titleSmall),
          Text(
            formatCurrency(summary.net),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: _green,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Setelah potongan yang tercatat',
            style: theme.textTheme.bodySmall,
          ),
          const Divider(height: 24),
          _amount(context, 'Pendapatan kotor', summary.gross, bold: true),
          for (final method in [
            ...FinanceSummary.channels,
            if (summary.payments.containsKey('Lainnya')) 'Lainnya',
          ])
            _amount(
              context,
              'Pembayaran $method',
              summary.payments[method] ?? 0,
            ),
          const Divider(height: 20),
          _amount(
            context,
            'Potongan usaha',
            summary.deductions == 0 ? 0 : -summary.deductions,
            bold: true,
          ),
          Text(
            'MDR & Promo: hanya diskon kasir tercatat; MDR belum dicatat.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Get.toNamed(Routes.reports),
            style: OutlinedButton.styleFrom(foregroundColor: _green),
            icon: const Icon(Icons.bar_chart_outlined, color: rochisRed),
            label: const Text('Laporan'),
          ),
        ],
      ),
    );
  }

  Widget _amount(
    BuildContext context,
    String label,
    double value, {
    bool bold = false,
  }) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.w700) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              formatCurrency(value),
              style: style,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _Merchant extends StatelessWidget {
  const _Merchant();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: rochisCream,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          const _Logo(size: 20),
          Text(
            'ROCHIS',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
  );
}

class _Logo extends StatelessWidget {
  const _Logo({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/rochis_logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

class _Activity extends StatelessWidget {
  const _Activity({required this.sale});
  final TransactionModel sale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final channel = FinanceSummary.channel(sale);
    return _Panel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: channel == 'QRIS' ? rochisGold : rochisCream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: channel == 'QRIS'
                ? const Icon(Icons.qr_code_2, color: rochisRed)
                : const _Logo(size: 30),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  sale.invoice,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$channel • ${formatDate(sale.createdAt)}',
                  style: theme.textTheme.bodySmall,
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    const _Merchant(),
                    Text(
                      '${sale.total > 0 ? '+' : ''}${formatCurrency(sale.total)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
