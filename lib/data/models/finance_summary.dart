import 'package:intl/intl.dart';

import 'models.dart';

DateTime financeDay(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
}

enum FinancePeriod {
  today('Hari ini'),
  week('7 hari'),
  month('1 bulan'),
  halfYear('6 bulan'),
  custom('Pilih tanggal');

  const FinancePeriod(this.label);
  final String label;

  DateTime start(DateTime end) {
    end = financeDay(end);
    return switch (this) {
      today || custom => end,
      week => DateTime(end.year, end.month, end.day - 6),
      month => _afterMonthsAgo(end, 1),
      halfYear => _afterMonthsAgo(end, 6),
    };
  }

  static DateTime _afterMonthsAgo(DateTime end, int months) {
    final month = DateTime(end.year, end.month - months);
    final last = DateTime(month.year, month.month + 1, 0).day;
    return DateTime(
      month.year,
      month.month,
      (end.day > last ? last : end.day) + 1,
    );
  }
}

class FinanceSummary {
  FinanceSummary(
    Iterable<TransactionModel> transactions,
    DateTime start,
    DateTime end,
  ) {
    final first = financeDay(start);
    final last = financeDay(end);
    final until = DateTime(last.year, last.month, last.day + 1);
    sales =
        transactions
            .where(
              (sale) =>
                  sale.items.isNotEmpty &&
                  !sale.createdAt.isBefore(first) &&
                  sale.createdAt.isBefore(until),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    for (final sale in sales) {
      gross += sale.subtotal;
      net += sale.total;
      payments.update(
        channel(sale),
        (total) => total + sale.total,
        ifAbsent: () => sale.total,
      );
    }
  }

  static const channels = ['QRIS', 'Tunai', 'Transfer'];
  static String channel(TransactionModel sale) =>
      switch (sale.paymentMethod.trim().toLowerCase()) {
        'qris' => 'QRIS',
        'tunai' => 'Tunai',
        'transfer' => 'Transfer',
        _ => 'Lainnya',
      };

  late final List<TransactionModel> sales;
  final payments = <String, double>{};
  double gross = 0;
  double net = 0;

  double get deductions => gross - net;
}

String financeCsv(Iterable<TransactionModel> sales) {
  String textField(String value) {
    if (RegExp(r'^[\s\uFEFF]*[=+@-]|^[\t\r\n]').hasMatch(value)) {
      value = "'$value";
    }
    return '"${value.replaceAll('"', '""')}"';
  }

  final date = DateFormat('dd-MM-yyyy HH:mm');
  return [
    '\uFEFFReferensi,Waktu,Merchant,Kasir,Pembayaran,Pendapatan kotor,Diskon,Pendapatan bersih',
    for (final sale in sales)
      [
        textField(sale.invoice),
        date.format(sale.createdAt.toLocal()),
        'ROCHIS',
        textField(sale.cashierName),
        textField(sale.paymentMethod),
        sale.subtotal,
        sale.subtotal - sale.total,
        sale.total,
      ].join(','),
  ].join('\r\n');
}
