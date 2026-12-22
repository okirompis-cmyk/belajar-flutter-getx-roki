import 'package:flutter_test/flutter_test.dart';

import 'package:belajar_flutter_get/data/models/models.dart';

void main() {
  test('total transaksi dan kembalian dihitung benar', () {
    final transaction = TransactionModel(
      id: '1',
      invoice: 'INV-1',
      createdAt: DateTime(2026, 1, 1),
      cashierName: 'Kasir',
      items: const [
        TransactionItemModel(
          productId: 'p1',
          productName: 'Beras',
          quantity: 2,
          price: 15000,
        ),
        TransactionItemModel(
          productId: 'p2',
          productName: 'Gula',
          quantity: 1,
          price: 12000,
        ),
      ],
      discount: 2000,
      paid: 50000,
      paymentMethod: 'Tunai',
    );

    expect(transaction.subtotal, 42000);
    expect(transaction.total, 40000);
    expect(transaction.change, 10000);
  });

  test('pengurangan stok dihitung dari kuantitas', () {
    final product = ProductModel(
      id: 'p1',
      name: 'Beras',
      sku: 'BR-1',
      category: 'Sembako',
      costPrice: 12000,
      salePrice: 15000,
      stock: 10,
      unit: 'kg',
      minimumStock: 2,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

    final updated = product.copyWith(stock: product.stock - 3);
    expect(updated.stock, 7);
  });
}
