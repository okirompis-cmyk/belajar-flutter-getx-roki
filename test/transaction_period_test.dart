import 'package:belajar_flutter_get/app/controllers/app_controller.dart';
import 'package:belajar_flutter_get/app/controllers/printer_controller.dart';
import 'package:belajar_flutter_get/core/constants/storage_keys.dart';
import 'package:belajar_flutter_get/core/services/notification_service.dart';
import 'package:belajar_flutter_get/core/services/receipt_generator_service.dart';
import 'package:belajar_flutter_get/core/services/storage_service.dart';
import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:belajar_flutter_get/data/repositories/repositories.dart';
import 'package:belajar_flutter_get/modules/transactions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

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
  testWidgets('riwayat harian berganti tengah malam tanpa menghapus data', (
    tester,
  ) async {
    addTearDown(Get.reset);
    var now = DateTime(2026, 12, 31, 23, 59, 59);
    final storage = _TransactionStorage([
      _sale('kemarin', DateTime(2026, 12, 30, 23, 59, 59)),
      _sale('pagi', DateTime(2026, 12, 31, 8)),
      _sale('malam', now.toUtc()),
    ]);
    final app = Get.put(
      AppController(
        AuthRepository(storage),
        ProductRepository(storage),
        CategoryRepository(storage),
        TransactionRepository(storage),
        NotificationService(),
      ),
    );
    Get.put<PrinterController>(
      PrinterController(storage, const ReceiptGeneratorService()),
      permanent: true,
    );
    await tester.pumpWidget(
      MaterialApp(home: TransactionsPage(now: () => now)),
    );
    expect(find.text('31 Desember 2026'), findsOneWidget);
    expect(find.text('2 transaksi'), findsOneWidget);
    expect(find.text('INV-malam'), findsOneWidget);
    expect(find.text('INV-pagi'), findsOneWidget);
    expect(find.text('INV-kemarin'), findsNothing);

    now = DateTime(2027, 1, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Belum ada transaksi hari ini'), findsOneWidget);
    expect(find.text('INV-malam'), findsNothing);
    expect(app.transactionList, hasLength(3));

    await tester.tap(find.text('Tahun'));
    await tester.pumpAndSettle();
    final yearFilter = tester.widget<DropdownButton<int>>(
      find.byType(DropdownButton<int>),
    );
    expect(yearFilter.items!.map((item) => item.value), [
      2026,
      2027,
      2028,
      2029,
      2030,
    ]);
    expect(yearFilter.value, 2027);
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2026').last);
    await tester.pumpAndSettle();
    expect(find.text('3 transaksi'), findsOneWidget);
    expect(find.text('31 Desember 2026'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('30 Desember 2026'), 150);
    expect(find.text('30 Desember 2026'), findsOneWidget);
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

class _TransactionStorage implements StorageService {
  _TransactionStorage(this.sales);

  final List<TransactionModel> sales;

  @override
  T? read<T>(String key) => null;

  @override
  List<Map<String, dynamic>> readList(String key) => switch (key) {
    StorageKeys.transactions => [for (final sale in sales) sale.toJson()],
    StorageKeys.categories => [
      const CategoryModel(id: 'm', name: 'Makanan').toJson(),
    ],
    _ => [],
  };

  @override
  Future<void> write(String key, dynamic value) => throw UnimplementedError();

  @override
  Future<void> writeList(String key, List<Map<String, dynamic>> value) =>
      throw UnimplementedError();

  @override
  Future<void> remove(String key) => throw UnimplementedError();
}
