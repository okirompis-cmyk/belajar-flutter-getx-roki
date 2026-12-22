import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../app/routes/app_routes.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) {
    Future.microtask(() async {
      await Get.find<AppController>().notifications.init();
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final app = Get.find<AppController>();
      Get.offAllNamed(
        app.currentUser.value == null ? Routes.login : Routes.shell,
      );
    });
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/rochis_logo.png',
              width: 220,
              height: 220,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context) {
    final email = TextEditingController();
    final password = TextEditingController();
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Image.asset(
            'assets/images/rochis_logo.png',
            height: 180,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: email,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () async {
              final user = app.auth.login(email.text, password.text);
              if (user == null) {
                Get.snackbar('Gagal', 'Email atau password salah');
                return;
              }
              await app.auth.setCurrentUser(user);
              app.currentUser.value = user;
              Get.offAllNamed(Routes.shell);
            },
            child: const Text('Masuk'),
          ),
          TextButton(
            onPressed: () => Get.toNamed(Routes.register),
            child: const Text('Belum punya akun? Daftar'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Autentikasi lokal ini untuk demonstrasi dan belum setara autentikasi server produksi.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});
  @override
  Widget build(BuildContext context) {
    final name = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    final confirm = TextEditingController();
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nama lengkap'),
          ),
          TextField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          TextField(
            controller: confirm,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Konfirmasi password'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty || !GetUtils.isEmail(email.text)) {
                Get.snackbar('Validasi', 'Nama dan email wajib valid');
                return;
              }
              if (password.text.length < 6) {
                Get.snackbar('Validasi', 'Password minimal 6 karakter');
                return;
              }
              if (password.text != confirm.text) {
                Get.snackbar('Validasi', 'Konfirmasi password tidak cocok');
                return;
              }
              try {
                await app.auth.register(
                  name: name.text,
                  email: email.text,
                  password: password.text,
                );
                Get.back();
                Get.snackbar('Berhasil', 'Akun berhasil dibuat');
              } catch (e) {
                Get.snackbar(
                  'Gagal',
                  e.toString().replaceAll('Exception:', '').trim(),
                );
              }
            },
            child: const Text('Daftar'),
          ),
        ],
      ),
    );
  }
}

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int index = 0;
  final pages = const [
    DashboardPage(),
    ProductsPage(),
    CashierPage(),
    TransactionsPage(),
    SettingsPage(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: pages[index],
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (v) => setState(() => index = v),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Produk',
        ),
        NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Kasir'),
        NavigationDestination(
          icon: Icon(Icons.receipt_long),
          label: 'Transaksi',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Profil',
        ),
      ],
    ),
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Obx(() {
      final today = app.transactionList
          .where(
            (t) =>
                t.createdAt.year == DateTime.now().year &&
                t.createdAt.month == DateTime.now().month &&
                t.createdAt.day == DateTime.now().day,
          )
          .toList();
      final low = app.productList
          .where((p) => p.stock <= p.minimumStock)
          .toList();
      final revenue = today.fold<double>(0, (sum, t) => sum + t.total);
      final stock = app.productList.fold<int>(0, (sum, p) => sum + p.stock);
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset(
                'assets/images/rochis_logo.png',
                height: 44,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              const Text('Kasir Warung'),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Halo, ${app.currentUser.value?.name ?? ''}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _stat('Produk', '${app.productList.length}', Icons.inventory),
                _stat('Total stok', '$stock', Icons.numbers),
                _stat('Transaksi hari ini', '${today.length}', Icons.receipt),
                _stat('Pendapatan', formatCurrency(revenue), Icons.payments),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('Stok menipis'),
                subtitle: Text(
                  low.isEmpty ? 'Tidak ada' : low.map((p) => p.name).join(', '),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  const ListTile(title: Text('Transaksi terbaru')),
                  ...app.transactionList
                      .take(5)
                      .map(
                        (t) => ListTile(
                          title: Text(t.invoice),
                          subtitle: Text(formatDate(t.createdAt)),
                          trailing: Text(formatCurrency(t.total)),
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () => Get.toNamed(Routes.inventory),
              child: const Text('Manajemen Stok'),
            ),
            FilledButton.tonal(
              onPressed: () => Get.toNamed(Routes.reports),
              child: const Text('Laporan Penjualan'),
            ),
            FilledButton.tonal(
              onPressed: () => Get.toNamed(Routes.categories),
              child: const Text('Kelola Kategori'),
            ),
          ],
        ),
      );
    });
  }

  Widget _stat(String title, String value, IconData icon) => SizedBox(
    width: 170,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            Text(title),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    ),
  );
}

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Produk')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editProduct(Get.context!, app),
        child: const Icon(Icons.add),
      ),
      body: Obx(
        () => app.productList.isEmpty
            ? const Center(child: Text('Belum ada produk'))
            : ListView.builder(
                itemCount: app.productList.length,
                itemBuilder: (_, i) {
                  final p = app.productList[i];
                  return ListTile(
                    title: Text(p.name),
                    subtitle: Text('${p.category} • Stok ${p.stock} ${p.unit}'),
                    trailing: Text(formatCurrency(p.salePrice)),
                    onTap: () => _editProduct(context, app, p),
                    onLongPress: () async {
                      final confirm = await Get.defaultDialog(
                        title: 'Hapus produk?',
                        middleText: p.name,
                        textConfirm: 'Hapus',
                        textCancel: 'Batal',
                      );
                      if (confirm == true) {
                        await app.products.delete(p.id);
                        app.reload();
                      }
                    },
                  );
                },
              ),
      ),
    );
  }

  Future<void> _editProduct(
    BuildContext context,
    AppController app, [
    ProductModel? original,
  ]) async {
    final name = TextEditingController(text: original?.name ?? '');
    final sku = TextEditingController(text: original?.sku ?? '');
    final cost = TextEditingController(
      text: original?.costPrice.toStringAsFixed(0) ?? '',
    );
    final sale = TextEditingController(
      text: original?.salePrice.toStringAsFixed(0) ?? '',
    );
    final stock = TextEditingController(
      text: original?.stock.toString() ?? '0',
    );
    final minimum = TextEditingController(
      text: original?.minimumStock.toString() ?? '5',
    );
    final unit = TextEditingController(text: original?.unit ?? 'pcs');
    var category =
        original?.category ??
        (app.categoryList.isEmpty ? 'Lainnya' : app.categoryList.first.name);
    await Get.dialog(
      AlertDialog(
        title: Text(original == null ? 'Tambah Produk' : 'Edit Produk'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: sku,
                decoration: const InputDecoration(labelText: 'SKU'),
              ),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: category,
                  items: app.categoryList
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.name,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => category = v ?? category,
                ),
              ),
              TextField(
                controller: cost,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga modal'),
              ),
              TextField(
                controller: sale,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga jual'),
              ),
              TextField(
                controller: stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok'),
              ),
              TextField(
                controller: minimum,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok minimum'),
              ),
              TextField(
                controller: unit,
                decoration: const InputDecoration(labelText: 'Satuan'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              final now = DateTime.now();
              final cp = double.tryParse(cost.text) ?? -1,
                  sp = double.tryParse(sale.text) ?? -1;
              final st = int.tryParse(stock.text) ?? -1,
                  mn = int.tryParse(minimum.text) ?? -1;
              if (name.text.trim().isEmpty ||
                  cp < 0 ||
                  sp < 0 ||
                  st < 0 ||
                  mn < 0) {
                Get.snackbar(
                  'Validasi',
                  'Lengkapi data dengan nilai yang valid',
                );
                return;
              }
              final p = ProductModel(
                id: original?.id ?? now.microsecondsSinceEpoch.toString(),
                name: name.text.trim(),
                sku: sku.text.trim(),
                category: category,
                costPrice: cp,
                salePrice: sp,
                stock: st,
                unit: unit.text.trim(),
                minimumStock: mn,
                createdAt: original?.createdAt ?? now,
                updatedAt: now,
              );
              await app.products.save(p);
              app.reload();
              Get.back();
              Get.snackbar('Berhasil', 'Produk disimpan');
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final controller = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Get.dialog(
            AlertDialog(
              title: const Text('Tambah kategori'),
              content: TextField(controller: controller),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (controller.text.trim().isEmpty) return;
                    await app.categories.save(
                      CategoryModel(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        name: controller.text.trim(),
                      ),
                    );
                    app.reload();
                    Get.back();
                  },
                  child: const Text('Simpan'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Obx(
        () => ListView(
          children: app.categoryList
              .map(
                (c) => ListTile(
                  title: Text(c.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await app.categories.delete(c.id);
                      app.reload();
                      if (app.productList.any((p) => p.category == c.name)) {
                        Get.snackbar(
                          'Info',
                          'Produk kategori ini dipertahankan sebagai kategori lama',
                        );
                      }
                    },
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class CashierPage extends StatefulWidget {
  const CashierPage({super.key});
  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  final cart = <String, int>{}.obs;
  final discount = TextEditingController();
  final paid = TextEditingController();
  String method = 'Tunai';
  bool processing = false;
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Kasir')),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView(
                children: app.productList
                    .map(
                      (p) => ListTile(
                        title: Text(p.name),
                        subtitle: Text('${p.stock} ${p.unit}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if ((cart[p.id] ?? 0) > 0)
                              IconButton(
                                onPressed: () => cart[p.id] = (cart[p.id]! - 1)
                                    .clamp(0, p.stock),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                            Text('${cart[p.id] ?? 0}'),
                            IconButton(
                              onPressed: () {
                                final qty = cart[p.id] ?? 0;
                                if (qty >= p.stock) {
                                  Get.snackbar('Stok', 'Stok tidak mencukupi');
                                  return;
                                }
                                cart[p.id] = qty + 1;
                              },
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          Obx(() {
            final subtotal = app.productList
                .where((p) => (cart[p.id] ?? 0) > 0)
                .fold<double>(0, (s, p) => s + p.salePrice * (cart[p.id] ?? 0));
            final disc = double.tryParse(discount.text) ?? 0;
            final total = (subtotal - disc)
                .clamp(0, double.infinity)
                .toDouble();
            final change = ((double.tryParse(paid.text) ?? 0) - total)
                .clamp(0, double.infinity)
                .toDouble();
            return Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: discount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Diskon'),
                      onChanged: (_) => setState(() {}),
                    ),
                    TextField(
                      controller: paid,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Uang dibayar',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: method,
                      items: const ['Tunai', 'Transfer', 'QRIS']
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => method = v ?? method),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Total ${formatCurrency(total)}\nKembalian ${formatCurrency(change)}',
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: processing
                            ? null
                            : () => _checkout(app, total),
                        child: const Text('Selesai & Bayar'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _checkout(AppController app, double total) async {
    if (processing) return;
    if (cart.isEmpty) {
      Get.snackbar('Keranjang', 'Keranjang masih kosong');
      return;
    }
    final paidValue = double.tryParse(paid.text) ?? 0;
    if (method == 'Tunai' && paidValue < total) {
      Get.snackbar('Pembayaran', 'Uang pembayaran kurang');
      return;
    }
    setState(() => processing = true);
    try {
      final items = <TransactionItemModel>[];
      for (final entry in cart.entries) {
        if (entry.value <= 0) {
          continue;
        }
        final p = app.productList.firstWhereOrNull((p) => p.id == entry.key);
        if (p == null || entry.value > p.stock) {
          throw Exception('Stok ${p?.name ?? 'produk'} tidak mencukupi');
        }
        items.add(
          TransactionItemModel(
            productId: p.id,
            productName: p.name,
            quantity: entry.value,
            price: p.salePrice,
          ),
        );
      }
      final now = DateTime.now();
      final transaction = TransactionModel(
        id: now.microsecondsSinceEpoch.toString(),
        invoice:
            'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.microsecondsSinceEpoch.toString().substring(8)}',
        createdAt: now,
        cashierName: app.currentUser.value?.name ?? 'Kasir',
        items: items,
        discount: double.tryParse(discount.text) ?? 0,
        paid: paidValue,
        paymentMethod: method,
      );
      await app.transactions.add(transaction);
      for (final item in items) {
        final p = app.productList.firstWhere((p) => p.id == item.productId);
        await app.products.save(
          p.copyWith(stock: p.stock - item.quantity, updatedAt: now),
        );
      }
      app.reload();
      cart.clear();
      discount.clear();
      paid.clear();
      await app.notifications.show(
        now.microsecondsSinceEpoch.remainder(100000),
        'Transaksi berhasil',
        '${transaction.invoice} • ${formatCurrency(transaction.total)}',
      );
      Get.snackbar('Berhasil', 'Transaksi tersimpan');
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
    } finally {
      if (mounted) setState(() => processing = false);
    }
  }
}

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Obx(
        () => app.transactionList.isEmpty
            ? const Center(child: Text('Belum ada transaksi'))
            : ListView.builder(
                itemCount: app.transactionList.length,
                itemBuilder: (_, i) {
                  final t = app.transactionList[i];
                  return ListTile(
                    title: Text(t.invoice),
                    subtitle: Text(
                      '${formatDate(t.createdAt)} • ${t.cashierName} • ${t.paymentMethod}',
                    ),
                    trailing: Text(formatCurrency(t.total)),
                    onTap: () => Get.dialog(
                      AlertDialog(
                        title: Text(t.invoice),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...t.items.map(
                              (item) =>
                                  Text('${item.productName} x${item.quantity}'),
                            ),
                            const Divider(),
                            Text('Total ${formatCurrency(t.total)}'),
                            Text('Dibayar ${formatCurrency(t.paid)}'),
                            Text('Kembalian ${formatCurrency(t.change)}'),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(),
                            child: const Text('Tutup'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Stok')),
      body: Obx(
        () => ListView(
          children: app.productList
              .map(
                (p) => ListTile(
                  title: Text(p.name),
                  subtitle: Text(
                    'Stok ${p.stock} ${p.unit} • Minimum ${p.minimumStock}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () async => _adjust(app, p, -1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () async => _adjust(app, p, 1),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Future<void> _adjust(AppController app, ProductModel p, int delta) async {
    final next = p.stock + delta;
    if (next < 0) return;
    await app.products.save(p.copyWith(stock: next, updatedAt: DateTime.now()));
    app.reload();
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Penjualan')),
      body: Obx(() {
        final now = DateTime.now();
        final today = app.transactionList.where(
          (t) =>
              t.createdAt.year == now.year &&
              t.createdAt.month == now.month &&
              t.createdAt.day == now.day,
        );
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final week = app.transactionList.where(
          (t) =>
              t.createdAt.isAfter(weekStart.subtract(const Duration(days: 1))),
        );
        final month = app.transactionList.where(
          (t) => t.createdAt.year == now.year && t.createdAt.month == now.month,
        );
        final sold = <String, int>{};
        for (final t in app.transactionList) {
          for (final i in t.items) {
            sold[i.productName] = (sold[i.productName] ?? 0) + i.quantity;
          }
        }
        final top = sold.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        double sum(Iterable<TransactionModel> ts) =>
            ts.fold(0, (v, t) => v + t.total);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              title: const Text('Pendapatan hari ini'),
              trailing: Text(formatCurrency(sum(today))),
            ),
            ListTile(
              title: const Text('Pendapatan mingguan'),
              trailing: Text(formatCurrency(sum(week))),
            ),
            ListTile(
              title: const Text('Pendapatan bulanan'),
              trailing: Text(formatCurrency(sum(month))),
            ),
            ListTile(
              title: const Text('Jumlah transaksi'),
              trailing: Text('${app.transactionList.length}'),
            ),
            const Divider(),
            const Text(
              'Produk paling banyak terjual',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...top
                .take(5)
                .map(
                  (e) => ListTile(
                    title: Text(e.key),
                    trailing: Text('${e.value}'),
                  ),
                ),
          ],
        );
      }),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              title: const Text('Pengguna'),
              subtitle: Text(app.currentUser.value?.email ?? ''),
            ),
            SwitchListTile(
              value: true,
              onChanged: (_) {},
              title: const Text('Notifikasi transaksi'),
            ),
            SwitchListTile(
              value: true,
              onChanged: (_) {},
              title: const Text('Notifikasi stok'),
            ),
            ListTile(
              title: const Text('Tentang autentikasi'),
              subtitle: const Text(
                'Autentikasi lokal adalah demonstrasi, bukan setara autentikasi server produksi.',
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () async {
                await app.logout();
                Get.offAllNamed(Routes.login);
              },
              child: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}
