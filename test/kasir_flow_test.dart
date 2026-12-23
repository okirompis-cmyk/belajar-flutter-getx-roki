import 'dart:io';

import 'package:belajar_flutter_get/app/bindings/initial_binding.dart';
import 'package:belajar_flutter_get/app/controllers/app_controller.dart';
import 'package:belajar_flutter_get/core/constants/storage_keys.dart';
import 'package:belajar_flutter_get/core/services/notification_service.dart';
import 'package:belajar_flutter_get/core/utils/formatters.dart';
import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:belajar_flutter_get/modules/kasir_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('waktu transaksi ditampilkan hingga menit', () {
    expect(formatDate(DateTime(2026, 12, 23, 9, 5)), '23-12-2026 • 09:05');
  });

  testWidgets('penjualan dan hapus produk memperbarui dashboard', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 820));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(Get.reset);

    final time = DateTime(2026, 12, 23);
    final product = ProductModel(
      id: 'sample',
      name: 'Makaroni Keju',
      sku: 'MK',
      category: 'Makanan',
      costPrice: 3000,
      salePrice: 5000,
      stock: 2,
      unit: 'pcs',
      minimumStock: 2,
      createdAt: time,
      updatedAt: time,
    );
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    await tester.runAsync(() async {
      final folder = await Directory.systemTemp.createTemp('rochis_test_');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProvider,
        (_) async => folder.path,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          pathProvider,
          null,
        ),
      );
      await GetStorage('GetStorage', folder.path, {
        StorageKeys.products: [product.toJson()],
        StorageKeys.categories: [
          const CategoryModel(id: 'm', name: 'Makanan').toJson(),
        ],
      }).initStorage;
    });
    Get.put<NotificationService>(_TestNotifications(), permanent: true);
    await tester.pumpWidget(
      GetMaterialApp(initialBinding: InitialBinding(), home: const ShellPage()),
    );
    final app = Get.find<AppController>();
    final nav = find.byType(NavigationBar);
    Finder tab(String label) =>
        find.descendant(of: nav, matching: find.text(label));
    expect(find.text('Makaroni Keju (2 pcs)'), findsOneWidget);

    await tester.tap(tab('Kasir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah Makaroni Keju'));
    await tester.pump();
    expect(
      find.text('Subtotal (1 item): ${formatCurrency(5000)}'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Kurangi Makaroni Keju'));
    await tester.pump();
    expect(
      find.text('Subtotal (0 item): ${formatCurrency(0)}'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Tambah Makaroni Keju'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, '10000');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Selesai & Bayar'));
    await tester.tap(find.text('Selesai & Bayar'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    final transaction = app.transactions.all().single;
    expect(app.products.all().single.stock, 1);
    expect(transaction.cashierName, 'ROKI');
    expect(transaction.change, 5000);
    await tester.tap(tab('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text(transaction.invoice), findsOneWidget);
    expect(find.text(formatDate(transaction.createdAt)), findsOneWidget);
    expect(find.text('Kasir: ROKI'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Tunai'), findsOneWidget);

    await tester.tap(tab('Produk'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus Makaroni Keju'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus produk?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(app.products.all(), hasLength(1));
    await tester.tap(find.byTooltip('Hapus Makaroni Keju'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(app.products.all(), isEmpty);
    expect(app.productList, isEmpty);
    expect(app.transactions.all(), hasLength(1));
    expect(find.text('Belum ada produk'), findsOneWidget);
    await tester.tap(tab('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada produk dengan stok menipis'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
  });
}

class _TestNotifications extends NotificationService {
  @override
  Future<void> show(int id, String title, String body) async {}
}
