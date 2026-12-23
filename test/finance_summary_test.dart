import 'package:belajar_flutter_get/data/models/finance_summary.dart';
import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionModel sale(
  String invoice,
  DateTime date,
  String method, {
  bool hasItems = true,
}) => TransactionModel(
  id: invoice,
  invoice: invoice,
  createdAt: date,
  cashierName: 'ROKI',
  items: [
    if (hasItems)
      const TransactionItemModel(
        productId: 'p',
        productName: 'Roti',
        quantity: 1,
        price: 9000,
      ),
  ],
  discount: 1000,
  paid: 10000,
  paymentMethod: method,
);

void main() {
  test(
    'periode kalender inklusif, pemasukan per kanal tanpa uang kembalian',
    () {
      final end = DateTime(2028, 3, 31);
      expect(FinancePeriod.week.start(end), DateTime(2028, 3, 25));
      expect(FinancePeriod.month.start(end), DateTime(2028, 3, 1));
      expect(FinancePeriod.halfYear.start(end), DateTime(2027, 10, 1));
      final summary = FinanceSummary(
        [
          sale('A', DateTime(2028, 3, 1), 'qris'),
          sale('B', DateTime(2028, 3, 31, 23, 59).toUtc(), 'Tunai'),
          sale('C', DateTime(2028, 2, 29, 23, 59), 'Tunai'),
          sale('D', DateTime(2028, 4, 1), 'Transfer'),
          sale('NON-SALE', end, 'Tunai', hasItems: false),
        ],
        FinancePeriod.month.start(end),
        end,
      );
      expect(summary.sales.map((sale) => sale.invoice), ['B', 'A']);
      expect(summary.gross, 18000);
      expect(summary.deductions, 2000);
      expect(summary.net, 16000);
      expect(summary.payments, {'Tunai': 8000, 'QRIS': 8000});
      final csv = financeCsv(
        summary.sales.where((sale) => FinanceSummary.channel(sale) == 'QRIS'),
      );
      expect(csv.split('\r\n'), hasLength(2));
      expect(
        csv,
        contains(
          '"A",01-03-2028 00:00,ROCHIS,"ROKI","qris",9000.0,1000.0,8000.0',
        ),
      );
    },
  );
}
