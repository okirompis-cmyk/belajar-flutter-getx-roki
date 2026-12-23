import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:belajar_flutter_get/data/models/sales_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'laporan memakai periode inklusif, diskon, dan modal saat penjualan',
    () {
      final sale = TransactionModel(
        id: '1',
        invoice: 'INV-1',
        createdAt: DateTime(2025, 12, 31, 23, 59),
        cashierName: 'ROKI',
        discount: 5000,
        paid: 15000,
        paymentMethod: 'QRIS',
        saleType: 'Online',
        items: const [
          TransactionItemModel(
            productId: 'a',
            productName: 'Makaroni',
            quantity: 2,
            price: 5000,
            unitCost: 3000,
            category: 'Makanan',
          ),
          TransactionItemModel(
            productId: 'b',
            productName: 'Teh',
            quantity: 1,
            price: 10000,
            unitCost: 4000,
            category: 'Minuman',
          ),
        ],
      );
      final restored = TransactionModel.fromJson(sale.toJson());
      final old = TransactionModel.fromJson({
        ...sale.toJson(),
        'createdAt': DateTime(2026, 1, 1).toIso8601String(),
        'saleType': null,
        'items': [
          const TransactionItemModel(
            productId: 'c',
            productName: 'Produk lama',
            quantity: 1,
            price: 8000,
          ).toJson(),
        ],
        'discount': 0,
      });
      final report = SalesReport(
        [restored, old],
        year: 2025,
        start: DateTime(2025, 12, 31),
        end: DateTime(2025, 12, 31),
      );
      expect(report.totals.revenue, 15000);
      expect(report.totals.profit, 5000);
      expect(report.totals.units, 3);
      expect(report.quantityByKind, {
        SalesProductKind.food: 2,
        SalesProductKind.drink: 1,
      });
      expect(report.rankedProducts, [
        (name: 'Makaroni', kind: SalesProductKind.food, quantity: 2),
        (name: 'Teh', kind: SalesProductKind.drink, quantity: 1),
      ]);
      expect(report.categories, {'Makanan': 7500.0, 'Minuman': 7500.0});
      expect(report.payments, {'QRIS': 1});
      expect(report.monthly.keys.single, DateTime(2025, 12));
      expect(report.yearly[2026]?.revenue, 8000);
      expect(report.yearly[2026]?.hasProfit, isFalse);
      final all = SalesReport([old, restored]);
      expect(all.totals.missingCosts, 1);
      expect(all.totals.profit, 5000);
      expect(all.categories['Tidak tercatat'], 8000);
    },
  );
}
