import 'dart:io';

import 'package:belajar_flutter_get/app/bindings/initial_binding.dart';
import 'package:belajar_flutter_get/app/controllers/app_controller.dart';
import 'package:belajar_flutter_get/app/routes/app_pages.dart';
import 'package:belajar_flutter_get/core/constants/rochis_palette.dart';
import 'package:belajar_flutter_get/core/constants/storage_keys.dart';
import 'package:belajar_flutter_get/core/services/notification_service.dart';
import 'package:belajar_flutter_get/core/utils/formatters.dart';
import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:belajar_flutter_get/modules/kasir_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
      GetMaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('id')],
        initialBinding: InitialBinding(),
        getPages: AppPages.routes,
        home: const ShellPage(),
      ),
    );
    final app = Get.find<AppController>();
    final nav = find.byType(NavigationBar);
    Finder tab(String label) =>
        find.descendant(of: nav, matching: find.text(label));
    expect(find.text('Sisa 2 pcs • SKU MK'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Transaksi terbaru'), findsNothing);
    expect(find.text('Laporan Penjualan'), findsNothing);
    final stockIcon = find.byIcon(Icons.warehouse_outlined);
    expect(tester.widget<Icon>(stockIcon).color, rochisRed);
    final badge = find.ancestor(
      of: stockIcon,
      matching: find.byType(CircleAvatar),
    );
    expect(tester.widget<CircleAvatar>(badge).backgroundColor, rochisGold);
    await tester.tap(stockIcon);
    await tester.pumpAndSettle();
    expect(find.text('Stok 2 pcs • Minimum 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah stok Makaroni Keju (SKU MK)'));
    await tester.pumpAndSettle();
    expect(find.text('Stok 3 pcs • Minimum 2'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada produk dengan stok menipis'), findsOneWidget);

    await tester.tap(tab('Produk'));
    await tester.pumpAndSettle();
    expect(find.text('Stok 3 pcs'), findsOneWidget);
    await tester.tap(find.text('Keranjang (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang kosong'), findsOneWidget);
    expect(find.text('Lanjut ke Kasir'), findsNothing);
    await tester.tap(find.text('Pilih produk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesan (1)'));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(nav).selectedIndex, 1);
    await tester.tap(find.text('Keranjang (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang Pesanan'), findsOneWidget);
    expect(find.text('Metode pembayaran'), findsNothing);
    expect(
      find.text('Subtotal (2 item): ${formatCurrency(10000)}'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Tambah Makaroni Keju'));
    await tester.pumpAndSettle();
    final cartAdd = find.byWidgetPredicate(
      (widget) =>
          widget is IconButton && widget.tooltip == 'Tambah Makaroni Keju',
    );
    expect(tester.widget<IconButton>(cartAdd).onPressed, isNull);
    await tester.tap(find.byTooltip('Kurangi Makaroni Keju'));
    await tester.pumpAndSettle();
    expect(app.cartItemCount, 2);
    await tester.tap(find.byTooltip('Hapus Makaroni Keju dari pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang kosong'), findsOneWidget);
    await tester.tap(find.text('Pilih produk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keranjang (1)'));
    await tester.pumpAndSettle();
    expect(app.products.all().single.stock, 3);
    expect(app.transactions.all(), isEmpty);
    await tester.tap(find.text('Lanjut ke Kasir'));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(nav).selectedIndex, 2);
    expect(find.text('Jenis penjualan'), findsNothing);
    expect(find.text('Eceran'), findsNothing);
    expect(find.text('Metode pembayaran'), findsOneWidget);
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
    await tester.tap(find.text('Pilih produk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesan (1)'));
    await tester.pumpAndSettle();
    expect(app.quantity('sample'), 2);
    await tester.tap(tab('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.warehouse_outlined));
    await tester.pumpAndSettle();
    final reduceStock = find.byTooltip('Kurangi stok Makaroni Keju (SKU MK)');
    await tester.tap(reduceStock);
    await tester.tap(reduceStock);
    await tester.pumpAndSettle();
    expect(find.text('Stok 1 pcs • Minimum 2'), findsOneWidget);
    expect(app.quantity('sample'), 1);
    await tester.tap(find.byTooltip('Tambah stok Makaroni Keju (SKU MK)'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sisa 2 pcs • SKU MK'), findsOneWidget);
    await tester.tap(tab('Kasir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah Makaroni Keju'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kurangi Makaroni Keju'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '10000');
    await tester.pumpAndSettle();
    final checkout = find.text('Selesai & Bayar');
    await Scrollable.ensureVisible(tester.element(checkout), alignment: 1);
    await tester.pumpAndSettle();
    await tester.tap(checkout);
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
    expect(find.byType(SliverGrid), findsOneWidget);
    final search = find.byType(TextField);
    await tester.enterText(search, 'tidak tersedia');
    await tester.pump();
    expect(find.text('Tidak ada produk yang cocok'), findsOneWidget);
    await tester.enterText(search, 'MK');
    await tester.pump();
    expect(find.text('Makaroni Keju'), findsOneWidget);

    const picker = MethodChannel('plugins.flutter.io/image_picker');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      picker,
      (_) async => File('assets/images/rochis_logo.png').absolute.path,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        picker,
        null,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('sample')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Pilih foto'));
      for (
        var i = 0;
        i < 100 && find.text('Ganti foto').evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
      }
    });
    expect(find.text('Ganti foto'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    final saved = app.products.all().single;
    expect(saved.photoBase64, isNotEmpty);
    expect(saved.copyWith(stock: 0).photoBase64, saved.photoBase64);
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sample')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus foto'));
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(app.products.all().single.photoBase64, isNull);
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
    expect(find.text('0'), findsOneWidget);
    expect(transaction.saleType, isNull);
    expect(transaction.items.single.unitCost, 3000);
    await tester.tap(find.byIcon(Icons.payments_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Keuangan'), findsOneWidget);
    expect(find.text('Pendapatan usaha'), findsOneWidget);
    expect(find.text('Pencairan'), findsNothing);
    expect(find.text(formatCurrency(transaction.total)), findsWidgets);
    final next = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Hari berikutnya',
    );
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    await tester.tap(find.byTooltip('Hari sebelumnya'));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(next).onPressed, isNotNull);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    final customDate = find.text('Pilih tanggal');
    await tester.ensureVisible(customDate);
    await tester.pumpAndSettle();
    await tester.tap(customDate.hitTestable());
    await tester.pumpAndSettle();
    final dialog = find.byType(DatePickerDialog);
    final financePicker = tester.widget<DatePickerDialog>(dialog);
    expect(financePicker.lastDate, DateUtils.dateOnly(DateTime.now()));
    final cancel = MaterialLocalizations.of(
      tester.element(dialog),
    ).cancelButtonLabel;
    await tester.tap(find.text(cancel).hitTestable());
    await tester.pumpAndSettle();
    final activity = find.text(transaction.invoice);
    final activityFilter = find.text('QRIS');
    await tester.ensureVisible(activityFilter);
    await tester.pumpAndSettle();
    await tester.tap(activityFilter.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('0 transaksi'), findsOneWidget);
    expect(activity, findsNothing);
    expect(find.text(formatCurrency(transaction.total)), findsWidgets);
    final allActivities = find.text('Semua');
    await tester.ensureVisible(allActivities);
    await tester.pumpAndSettle();
    await tester.tap(allActivities.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('1 transaksi'), findsOneWidget);
    expect(activity, findsOneWidget);
    await tester.ensureVisible(find.text('Laporan'));
    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Analisis Penjualan'), findsOneWidget);
    expect(find.text('Total laba kotor'), findsOneWidget);
    expect(find.text(formatCurrency(2000)), findsWidgets);

    Finder cardValue(String title, String value) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
      matching: find.text(value),
    );
    const foodCard = 'Produk makanan terjual';
    const drinkCard = 'Produk minuman terjual';
    expect(cardValue(foodCard, '1 porsi'), findsOneWidget);
    expect(cardValue(drinkCard, '0 cup'), findsOneWidget);

    app.transactionList.assignAll([
      for (final month in [1, 2])
        TransactionModel.fromJson({
          ...transaction.toJson(),
          'createdAt': DateTime(2027, month, 28, 23, 59).toIso8601String(),
          'saleType': month == 1 ? 'Eceran' : null,
          'items': [
            transaction.items.single.toJson(),
            TransactionItemModel(
              productId: 'drink-$month',
              productName: month == 1 ? 'Es Teh' : 'Es Jeruk',
              quantity: month == 1 ? 3 : 1,
              price: 4000,
              category: 'Minuman',
            ).toJson(),
            if (month == 1)
              const TransactionItemModel(
                productId: 'other',
                productName: 'Produk lainnya',
                quantity: 4,
                price: 4000,
              ).toJson(),
          ],
        }),
    ]);
    await tester.pumpAndSettle();
    final filters = find.byType(DropdownMenu<int>);
    final years = tester.widget<DropdownMenu<int>>(filters.first);
    expect(
      years.dropdownMenuEntries.map((entry) => entry.value),
      containsAllInOrder([0, 2027, 2028, 2029, 2030]),
    );
    await tester.tap(filters.first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, '2027').hitTestable());
    await tester.pumpAndSettle();
    expect(cardValue(foodCard, '2 porsi'), findsOneWidget);
    expect(cardValue(drinkCard, '4 cup'), findsOneWidget);
    expect(find.text('Produk terjual'), findsNothing);
    expect(find.text('4 item'), findsNothing);
    expect(find.text('Produk terlaris'), findsNothing);
    expect(find.text('Kategori terlaris'), findsNothing);
    expect(find.text('Minuman terlaris'), findsNothing);
    final reportScroll = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    await tester.tap(filters.last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(MenuItemButton, 'Februari').hitTestable(),
    );
    await tester.pumpAndSettle();
    expect(cardValue(foodCard, '1 porsi'), findsOneWidget);
    expect(cardValue(drinkCard, '1 cup'), findsOneWidget);
    final salesTypeTitle = find.text('Jenis penjualan');
    await tester.scrollUntilVisible(
      salesTypeTitle,
      150,
      scrollable: reportScroll,
    );
    final salesTypeCard = find.ancestor(
      of: salesTypeTitle,
      matching: find.byType(Card),
    );
    Finder salesType(String label) =>
        find.descendant(of: salesTypeCard, matching: find.text(label));
    expect(salesType('Makanan · 50%'), findsOneWidget);
    expect(salesType('Minuman · 50%'), findsOneWidget);
    expect(
      salesType('Berdasarkan jumlah porsi dan cup terjual'),
      findsOneWidget,
    );
    expect(salesType('Tidak tercatat · 100%'), findsNothing);
    expect(salesType('Eceran · 100%'), findsNothing);
    final reportDateButton = find.text('Pilih tanggal');
    await tester.scrollUntilVisible(
      reportDateButton,
      -150,
      scrollable: reportScroll,
    );
    await tester.ensureVisible(reportDateButton);
    await tester.pumpAndSettle();
    await tester.tap(reportDateButton.hitTestable());
    await tester.pumpAndSettle();
    final pickerDialog = tester.widget<DateRangePickerDialog>(
      find.byType(DateRangePickerDialog),
    );
    expect(pickerDialog.firstDate, DateTime(2027, 2, 1));
    expect(pickerDialog.lastDate, DateTime(2027, 2, 28));
  });
}

class _TestNotifications extends NotificationService {
  @override
  Future<void> show(int id, String title, String body) async {}
}
