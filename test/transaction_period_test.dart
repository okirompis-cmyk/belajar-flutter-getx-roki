import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:belajar_flutter_get/modules/transactions_page.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionModel _sale(String id, DateTime date) => TransactionModel(
  id: id,
  invoice: 'INV-$id',
  createdAt: date,
  cashierName: 'ROKI',
  items: const [],
  discount: 0,
  paid: 0,
  paymentMethod: 'QRIS',
);

void main() {
  test('24 jam memakai kedua batas inklusif dan menolak waktu mendatang', () {
    final now = DateTime.utc(2026, 1, 1, 10);
    final cutoff = now.subtract(const Duration(hours: 24));
    const tick = Duration(microseconds: 1);
    final older = _sale('older', cutoff.subtract(tick));
    final boundary = _sale('boundary', cutoff.toLocal());
    final newest = _sale('now', now);
    final future = _sale('future', now.add(tick));
    final all = [boundary, future, older, newest];

    expect(transactionsInPeriod(all, TransactionPeriod.last24Hours, now: now), [
      newest,
      boundary,
    ]);
    expect(
      transactionsInPeriod(
        all,
        TransactionPeriod.last24Hours,
        now: now.add(tick),
      ),
      [future, newest],
    );
    expect(transactionsInPeriod(all, TransactionPeriod.all, now: now), [
      future,
      newest,
      boundary,
      older,
    ]);
    expect(all, [boundary, future, older, newest]);
  });

  test('Bulan dan Tahun mengikuti batas kalender lokal', () {
    final now = DateTime(2026, 2, 1);
    final jan = DateTime(2026, 1);
    final lastDecember = _sale(
      'old',
      jan.subtract(const Duration(microseconds: 1)).toUtc(),
    );
    final firstJanuary = _sale('jan', jan.toUtc());
    final firstFebruary = _sale('feb', now.toUtc());
    final all = [firstJanuary, lastDecember, firstFebruary];

    expect(
      transactionsInPeriod(all, TransactionPeriod.month, now: now, month: 1),
      [firstJanuary],
    );
    expect(transactionsInPeriod(all, TransactionPeriod.month, now: now), [
      firstFebruary,
    ]);
    expect(
      transactionsInPeriod(all, TransactionPeriod.year, now: now, year: 2025),
      [lastDecember],
    );
    expect(transactionsInPeriod(all, TransactionPeriod.year, now: now), [
      firstFebruary,
      firstJanuary,
    ]);
  });
}
