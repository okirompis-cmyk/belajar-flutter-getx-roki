import 'models.dart';

class SalesTotals {
  double revenue = 0;
  double profit = 0;
  int units = 0;
  int transactions = 0;
  int missingCosts = 0;

  bool get hasProfit => transactions > missingCosts;

  void add(TransactionModel sale) {
    revenue += sale.total;
    units += sale.itemCount;
    transactions++;
    if (sale.items.any((item) => item.unitCost == null)) {
      missingCosts++;
    } else {
      profit +=
          sale.total -
          sale.items.fold<double>(
            0,
            (sum, item) => sum + item.unitCost! * item.quantity,
          );
    }
  }
}

class SalesReport {
  SalesReport(
    Iterable<TransactionModel> sales, {
    int? year,
    DateTime? start,
    DateTime? end,
  }) {
    for (final sale in sales) {
      final local = sale.createdAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      yearly.putIfAbsent(day.year, SalesTotals.new).add(sale);
      if ((year != null && day.year != year) ||
          (start != null && day.isBefore(start)) ||
          (end != null && day.isAfter(end))) {
        continue;
      }
      totals.add(sale);
      monthly
          .putIfAbsent(DateTime(day.year, day.month), SalesTotals.new)
          .add(sale);
      final type = sale.saleType ?? 'Tidak tercatat';
      saleTypes.update(type, (value) => value + 1, ifAbsent: () => 1);
      payments.update(
        sale.paymentMethod,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      final subtotal = sale.subtotal;
      for (final item in sale.items) {
        productNames.putIfAbsent(item.productId, () => item.productName);
        unitsByProduct.update(
          item.productId,
          (value) => value + item.quantity,
          ifAbsent: () => item.quantity,
        );
        final category = item.category ?? 'Tidak tercatat';
        // Allocate the invoice discount proportionally to each item's subtotal.
        final net = subtotal == 0 ? 0.0 : sale.total * item.subtotal / subtotal;
        categories.update(
          category,
          (value) => value + net,
          ifAbsent: () => net,
        );
      }
    }
  }

  final totals = SalesTotals();
  final yearly = <int, SalesTotals>{};
  final monthly = <DateTime, SalesTotals>{};
  final unitsByProduct = <String, int>{};
  final productNames = <String, String>{};
  final categories = <String, double>{};
  final saleTypes = <String, int>{};
  final payments = <String, int>{};
}
