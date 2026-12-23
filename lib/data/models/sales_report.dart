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

enum SalesProductKind {
  food('porsi'),
  drink('cup'),
  other('item');

  const SalesProductKind(this.label);

  final String label;

  static SalesProductKind fromCategory(String? category) =>
      switch (category?.trim().toLowerCase()) {
        'makanan' => food,
        'minuman' => drink,
        _ => other,
      };
}

typedef SoldProduct = ({String name, SalesProductKind kind, int quantity});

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
      payments.update(
        sale.paymentMethod,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      final subtotal = sale.subtotal;
      for (final item in sale.items) {
        final kind = SalesProductKind.fromCategory(item.category);
        quantityByKind.update(
          kind,
          (quantity) => quantity + item.quantity,
          ifAbsent: () => item.quantity,
        );
        final key = (item.productId, kind);
        final previous = _products[key];
        _products[key] = (
          name: previous?.name ?? item.productName,
          kind: kind,
          quantity: (previous?.quantity ?? 0) + item.quantity,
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
  final quantityByKind = <SalesProductKind, int>{};
  final _products = <(String, SalesProductKind), SoldProduct>{};

  List<SoldProduct> get rankedProducts =>
      _products.values.toList()..sort((a, b) {
        final byQuantity = b.quantity.compareTo(a.quantity);
        return byQuantity != 0 ? byQuantity : a.name.compareTo(b.name);
      });

  final categories = <String, double>{};
  final payments = <String, int>{};
}
