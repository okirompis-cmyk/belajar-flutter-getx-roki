import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../app/controllers/app_controller.dart';
import '../core/constants/rochis_palette.dart';
import '../core/utils/formatters.dart';
import '../data/models/sales_report.dart';

const _months = [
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
final _number = NumberFormat.decimalPattern('id_ID');
String _dateLabel(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';
String _quantityLabel(int quantity, SalesProductKind kind) =>
    '${_number.format(quantity)} ${kind.label}';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int? _year;
  int? _month;
  DateTimeRange? _range;

  Future<void> _pickRange(DateTime firstDate, DateTime lastDate) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: _range,
      helpText: 'Pilih periode penjualan',
      saveText: 'Terapkan',
    );
    if (mounted && range != null) setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Analisis Penjualan')),
      body: Obx(() {
        const lastYear = 2030;
        final sales = app.transactionList;
        final firstYear = sales.fold<int>(
          2026,
          (first, sale) => math.min(first, sale.createdAt.toLocal().year),
        );
        final year = _year;
        final month = _month;
        final firstDate = DateTime(year ?? firstYear, month ?? 1);
        final lastDate = month == null
            ? DateTime(year ?? lastYear, 12, 31)
            : DateTime(year!, month + 1, 0);
        final range = _range;
        final report = SalesReport(
          sales,
          year: year,
          start: range?.start ?? (month == null ? null : firstDate),
          end: range?.end ?? (month == null ? null : lastDate),
        );
        final totals = report.totals;
        final categories = report.categories.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final products = report.rankedProducts;
        final foodSold = report.quantityByKind[SalesProductKind.food] ?? 0;
        final drinksSold = report.quantityByKind[SalesProductKind.drink] ?? 0;
        final monthly = report.monthly.keys.toList()..sort();
        final annual = report.yearly.keys.toList()..sort();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Text(
                      'Laporan Penjualan ROCHIS',
                      style: theme.textTheme.headlineSmall,
                    ),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        DropdownMenu<int>(
                          label: const Text('Tahun'),
                          trailingIcon: const Icon(
                            Icons.arrow_drop_down,
                            color: rochisRed,
                          ),
                          selectedTrailingIcon: const Icon(
                            Icons.arrow_drop_up,
                            color: rochisRed,
                          ),
                          selectOnly: true,
                          menuHeight: 300,
                          initialSelection: year ?? 0,
                          dropdownMenuEntries: [
                            const DropdownMenuEntry(
                              value: 0,
                              label: 'Semua tahun',
                            ),
                            for (
                              var option = firstYear;
                              option <= lastYear;
                              option++
                            )
                              DropdownMenuEntry(
                                value: option,
                                label: '$option',
                              ),
                          ],
                          onSelected: (selected) => setState(() {
                            _year = selected == 0 ? null : selected;
                            if (_year == null) _month = null;
                            _range = null;
                          }),
                        ),
                        DropdownMenu<int>(
                          label: const Text('Bulan'),
                          trailingIcon: Icon(
                            Icons.arrow_drop_down,
                            color: year == null ? null : rochisRed,
                          ),
                          selectedTrailingIcon: const Icon(
                            Icons.arrow_drop_up,
                            color: rochisRed,
                          ),
                          enabled: year != null,
                          selectOnly: true,
                          menuHeight: 300,
                          initialSelection: month ?? 0,
                          dropdownMenuEntries: [
                            const DropdownMenuEntry(
                              value: 0,
                              label: 'Semua bulan',
                            ),
                            for (var index = 0; index < _months.length; index++)
                              DropdownMenuEntry(
                                value: index + 1,
                                label: _months[index],
                              ),
                          ],
                          onSelected: (selected) => setState(() {
                            _month = selected == 0 ? null : selected;
                            _range = null;
                          }),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _pickRange(firstDate, lastDate),
                          icon: const Icon(
                            Icons.date_range_outlined,
                            color: rochisRed,
                          ),
                          label: Text(
                            range == null
                                ? 'Pilih tanggal'
                                : '${_dateLabel(range.start)} – ${_dateLabel(range.end)}',
                          ),
                        ),
                        if (range != null)
                          IconButton(
                            color: rochisRed,
                            tooltip: 'Hapus filter tanggal',
                            onPressed: () => setState(() => _range = null),
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _reportRow([
              _panel(
                'Total penjualan',
                _metric(context, formatCurrency(totals.revenue)),
              ),
              _panel(
                'Total laba kotor',
                _metric(
                  context,
                  totals.hasProfit ? formatCurrency(totals.profit) : '—',
                ),
              ),
              _panel(
                'Produk makanan terjual',
                _metric(
                  context,
                  _quantityLabel(foodSold, SalesProductKind.food),
                ),
              ),
              _panel(
                'Produk minuman terjual',
                _metric(
                  context,
                  _quantityLabel(drinksSold, SalesProductKind.drink),
                ),
              ),
            ], minWidth: 180),
            if (totals.missingCosts > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Laba tidak mencakup ${totals.missingCosts} transaksi lama tanpa data harga modal.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (totals.transactions == 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Tidak ada transaksi pada periode ini.'),
              ),
            const SizedBox(height: 12),
            _panel(
              'Penjualan vs laba per bulan',
              _bars(context, [
                for (final month in monthly)
                  (
                    '${_months[month.month - 1]} ${month.year}',
                    report.monthly[month]!,
                  ),
              ], showProfit: true),
            ),
            const SizedBox(height: 12),
            _reportRow([
              _panel(
                'Jenis penjualan',
                _donut(context, {
                  if (report.quantityByKind[SalesProductKind.food]
                      case final porsi? when porsi > 0)
                    'Makanan': porsi,
                  if (report.quantityByKind[SalesProductKind.drink]
                      case final cup? when cup > 0)
                    'Minuman': cup,
                }, caption: 'Berdasarkan jumlah porsi dan cup terjual'),
              ),
              _panel('Cara pembayaran', _donut(context, report.payments)),
            ], minWidth: 265),
            const SizedBox(height: 12),
            _reportRow([
              _panel(
                'Penjualan per tahun',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Perbandingan seluruh tahun, tanpa filter periode.',
                    ),
                    const SizedBox(height: 8),
                    _bars(context, [
                      for (final year in annual)
                        ('$year', report.yearly[year]!),
                    ]),
                  ],
                ),
              ),
              _panel(
                'Penjualan per kategori',
                categories.isEmpty
                    ? _empty
                    : _ranking(
                        context,
                        categories,
                        (entry) => entry.key,
                        (entry) => formatCurrency(entry.value),
                        shareOf: totals.revenue,
                      ),
              ),
            ], minWidth: 320),
            const SizedBox(height: 12),
            _panel(
              '10 produk terlaris',
              products.isEmpty
                  ? _empty
                  : _ranking(
                      context,
                      [
                        for (final product in products.take(10))
                          MapEntry(product, product.quantity),
                      ],
                      (entry) => entry.key.name,
                      (entry) => _quantityLabel(entry.value, entry.key.kind),
                    ),
            ),
          ],
        );
      }),
    );
  }
}

const _empty = Text('Belum ada data');

Widget _reportRow(List<Widget> cards, {required double minWidth}) =>
    LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = ((constraints.maxWidth + gap) / (minWidth + gap))
            .floor()
            .clamp(1, cards.length);
        final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );

Widget _panel(String title, Widget child) => Card(
  child: Padding(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        child,
      ],
    ),
  ),
);

Widget _metric(BuildContext context, String value) =>
    Text(value, style: Theme.of(context).textTheme.titleLarge);

Widget _ranking<K, T extends num>(
  BuildContext context,
  List<MapEntry<K, T>> entries,
  String Function(MapEntry<K, T>) label,
  String Function(MapEntry<K, T>) valueLabel, {
  double? shareOf,
}) {
  final colors = Theme.of(context).colorScheme;
  final peak = entries.fold<num>(0, (max, e) => math.max(max, e.value));
  return Column(
    spacing: 10,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final e in entries)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              '${label(e)} · ${valueLabel(e)}'
              '${shareOf != null && shareOf > 0 ? ' (${_percent(e.value / shareOf)})' : ''}',
            ),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: peak == 0 ? 0 : e.value / peak,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: colors.primary,
                backgroundColor: colors.surfaceContainerLow,
              ),
            ),
          ],
        ),
    ],
  );
}

String _percent(double fraction) =>
    '${_number.format((fraction * 1000).round() / 10)}%';

Widget _legend(Color color, String label) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 6,
  children: [
    Icon(Icons.circle, size: 11, color: color),
    Flexible(child: Text(label)),
  ],
);

Widget _bars(
  BuildContext context,
  List<(String, SalesTotals)> groups, {
  bool showProfit = false,
}) {
  if (groups.isEmpty) return _empty;
  final colors = Theme.of(context).colorScheme;
  final max = groups.fold<double>(
    0,
    (max, e) =>
        math.max(max, math.max(e.$2.revenue, showProfit ? e.$2.profit : 0)),
  );
  final min = groups.fold<double>(
    0,
    (min, e) => math.min(min, showProfit ? e.$2.profit : 0),
  );
  final span = max == min ? 1.0 : max - min;
  const height = 94.0;
  final baseline = height * max / span;
  Widget bar(double value, Color color) => Positioned(
    top: baseline - math.max(0, value) / span * height,
    left: 0,
    right: 0,
    height: value.abs() / span * height,
    child: ColoredBox(color: color),
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      if (showProfit)
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _legend(colors.primary, 'Penjualan'),
            _legend(colors.secondary, 'Laba kotor'),
          ],
        ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, totals) in groups)
              SizedBox(
                width: 103,
                child: Column(
                  spacing: 4,
                  children: [
                    SizedBox(
                      height: height + 1,
                      child: Stack(
                        children: [
                          Positioned(
                            top: baseline,
                            left: 0,
                            right: 0,
                            child: Divider(
                              height: 1,
                              color: colors.outlineVariant,
                            ),
                          ),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 4,
                              children: [
                                SizedBox(
                                  height: height,
                                  width: 22,
                                  child: Stack(
                                    children: [
                                      bar(totals.revenue, colors.primary),
                                    ],
                                  ),
                                ),
                                if (showProfit)
                                  SizedBox(
                                    height: height,
                                    width: 22,
                                    child: Stack(
                                      children: [
                                        if (totals.hasProfit)
                                          bar(totals.profit, colors.secondary),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      formatCurrency(totals.revenue),
                      textAlign: TextAlign.center,
                    ),
                    if (showProfit)
                      Text(
                        totals.hasProfit ? formatCurrency(totals.profit) : '—',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.secondary),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

Widget _donut(
  BuildContext context,
  Map<String, int> values, {
  String caption = 'Berdasarkan jumlah transaksi',
}) {
  if (values.isEmpty) return _empty;
  final theme = Theme.of(context);
  final colors = [
    theme.colorScheme.primary,
    theme.colorScheme.secondary,
    const Color(0xFF8A4C23),
    const Color(0xFFFAC96B),
  ];
  final entries = values.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final total = values.values.fold(0, (sum, value) => sum + value);
  return Column(
    spacing: 10,
    children: [
      SizedBox.square(
        dimension: 120,
        child: CustomPaint(
          painter: _DonutPainter([
            for (final entry in entries) entry.value / total,
          ], colors),
          child: Center(
            child: Text(
              _number.format(total),
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
      ),
      for (var i = 0; i < entries.length; i++)
        _legend(
          colors[i % colors.length],
          '${entries[i].key} · ${_percent(entries[i].value / total)}',
        ),
      Text(caption, textAlign: TextAlign.center),
    ],
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.fractions, this.colors);
  final List<double> fractions;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(12);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18;
    var start = -math.pi / 2;
    for (var i = 0; i < fractions.length; i++) {
      final sweep = fractions[i] * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        paint..color = colors[i % colors.length],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
