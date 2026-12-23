import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../app/routes/app_routes.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final app = Get.find<AppController>();
      Get.offAllNamed(
        app.currentUser.value == null ? Routes.login : Routes.shell,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLow,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/rochis_logo.png',
                semanticLabel: 'Logo ROCHIS',
                width: 200,
                height: 200,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
              Text('Kasir ROCHIS', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              const Text('Makaroni Keju'),
              const SizedBox(height: 22),
              const SizedBox(
                width: 96,
                child: LinearProgressIndicator(semanticsLabel: 'Memuat kasir'),
              ),
            ],
          ),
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
    body: IndexedStack(index: index, children: pages),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (v) => setState(() => index = v),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Produk',
        ),
        NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Kasir'),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Transaksi',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Obx(() {
      final now = DateTime.now();
      final today = app.transactionList
          .where((t) => DateUtils.isSameDay(t.createdAt.toLocal(), now))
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
                semanticLabel: 'Logo ROCHIS',
              ),
              const SizedBox(width: 12),
              const Text('Kasir ROCHIS'),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Halo, ${app.currentUser.value?.name ?? 'Kasir'}',
              style: theme.textTheme.headlineSmall,
            ),
            const Text('Ringkasan penjualan hari ini'),
            const SizedBox(height: 16),
            for (final row in [
              [
                _stat(
                  context,
                  'Produk',
                  '${app.productList.length}',
                  Icons.inventory_2_outlined,
                ),
                _stat(
                  context,
                  'Total stok',
                  '$stock',
                  Icons.warehouse_outlined,
                ),
              ],
              [
                _stat(
                  context,
                  'Transaksi hari ini',
                  '${today.length}',
                  Icons.receipt_outlined,
                ),
                _stat(
                  context,
                  'Pendapatan',
                  formatCurrency(revenue),
                  Icons.payments_outlined,
                ),
              ],
            ]) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: row.first),
                    const SizedBox(width: 12),
                    Expanded(child: row.last),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.warning_amber_rounded,
                  color: colors.secondary,
                ),
                title: const Text('Stok menipis'),
                subtitle: Text(
                  low.isEmpty
                      ? 'Tidak ada produk dengan stok menipis'
                      : low
                            .map((p) => '${p.name} (${p.stock} ${p.unit})')
                            .join('\n'),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Get.toNamed(Routes.inventory),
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

  Widget _stat(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: theme.colorScheme.primaryContainer,
              foregroundColor: theme.colorScheme.onPrimaryContainer,
              child: Icon(icon, size: 20),
            ),
            const SizedBox(height: 8),
            Text(title, style: theme.textTheme.labelMedium),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Produk')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah produk',
        onPressed: () => _editProduct(context, app),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        final products = app.productList.toList();
        if (products.isEmpty) {
          return const Center(child: Text('Belum ada produk'));
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final p = products[i];
            return Card(
              key: ValueKey(p.id),
              child: ListTile(
                title: Text(p.name),
                subtitle: Text(
                  '${p.category} • Stok ${p.stock} ${p.unit}\n${formatCurrency(p.salePrice)}',
                ),
                isThreeLine: true,
                onTap: () => _editProduct(context, app, p),
                trailing: IconButton(
                  tooltip: 'Hapus ${p.name}',
                  color: Theme.of(context).colorScheme.secondary,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteProduct(context, app, p),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Future<void> _deleteProduct(
    BuildContext context,
    AppController app,
    ProductModel product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('“${product.name}” akan dihapus dari daftar produk.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.secondary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await app.products.delete(product.id);
      app.reload();
    } catch (_) {
      Get.snackbar('Gagal', 'Produk tidak dapat dihapus');
    }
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
  void dispose() {
    discount.dispose();
    paid.dispose();
    super.dispose();
  }

  double? _amount(TextEditingController field) {
    final text = field.text.trim();
    if (text.isEmpty) return 0;
    final value = double.tryParse(text);
    return value != null && value.isFinite && value >= 0 ? value : null;
  }

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kasir')),
      body: Obx(() {
        final products = app.productList.toList();
        final productIds = {for (final p in products) p.id};
        final quantities = Map<String, int>.fromEntries(
          cart.entries.where((entry) => productIds.contains(entry.key)),
        );
        final subtotal = products.fold<double>(
          0,
          (sum, p) => sum + p.salePrice * (quantities[p.id] ?? 0),
        );
        final count = products.fold<int>(
          0,
          (sum, p) => sum + (quantities[p.id] ?? 0),
        );
        final discountValue = _amount(discount);
        final paidValue = _amount(paid);
        final total = (subtotal - (discountValue ?? 0)).clamp(0, subtotal);
        final change = ((paidValue ?? 0) - total).clamp(0, double.infinity);
        final invalidDiscount =
            discountValue == null || discountValue > subtotal;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length + 2,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  products.isEmpty ? 'Belum ada produk' : 'Pilih produk',
                  style: theme.textTheme.titleLarge,
                ),
              );
            }
            if (i <= products.length) {
              final p = products[i - 1];
              final qty = quantities[p.id] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(p.name),
                    subtitle: Text(
                      '${formatCurrency(p.salePrice)}\nStok ${p.stock} ${p.unit}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Kurangi ${p.name}',
                          onPressed: processing || qty == 0
                              ? null
                              : () {
                                  if (qty == 1) {
                                    cart.remove(p.id);
                                  } else {
                                    cart[p.id] = qty - 1;
                                  }
                                },
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$qty', semanticsLabel: '$qty dipilih'),
                        IconButton(
                          tooltip: 'Tambah ${p.name}',
                          onPressed: processing || qty >= p.stock
                              ? null
                              : () => cart[p.id] = qty + 1,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ringkasan pembayaran',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text('Subtotal ($count item): ${formatCurrency(subtotal)}'),
                    const SizedBox(height: 12),
                    TextField(
                      controller: discount,
                      enabled: !processing,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Diskon (Rp)',
                        errorText: invalidDiscount
                            ? 'Diskon harus antara Rp0 dan subtotal'
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Metode pembayaran',
                      ),
                      initialValue: method,
                      items: const ['Tunai', 'Transfer', 'QRIS']
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: processing
                          ? null
                          : (v) => setState(() => method = v ?? method),
                    ),
                    if (method == 'Tunai') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: paid,
                        enabled: !processing,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Uang dibayar (Rp)',
                          errorText: paidValue == null
                              ? 'Masukkan nominal yang valid'
                              : null,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                    const Divider(height: 24),
                    Text(
                      'Total: ${formatCurrency(total)}',
                      style: theme.textTheme.titleLarge,
                    ),
                    if (method == 'Tunai')
                      Text('Kembalian: ${formatCurrency(change)}'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed:
                          processing ||
                              count == 0 ||
                              invalidDiscount ||
                              (method == 'Tunai' && paidValue == null)
                          ? null
                          : () => _checkout(
                              app,
                              quantities,
                              discountValue,
                              method == 'Tunai' ? paidValue! : total.toDouble(),
                              total.toDouble(),
                            ),
                      child: Text(
                        processing ? 'Menyimpan…' : 'Selesai & Bayar',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Future<void> _checkout(
    AppController app,
    Map<String, int> quantities,
    double discountValue,
    double paidValue,
    double total,
  ) async {
    if (processing || quantities.isEmpty) return;
    if (method == 'Tunai' && paidValue < total) {
      Get.snackbar('Pembayaran', 'Uang pembayaran kurang');
      return;
    }
    setState(() => processing = true);
    try {
      final items = <TransactionItemModel>[];
      for (final entry in quantities.entries) {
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
        cashierName: 'ROKI',
        items: items,
        discount: discountValue,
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
      if (mounted) {
        cart.clear();
        discount.clear();
        paid.clear();
        Get.snackbar('Berhasil', 'Transaksi tersimpan');
      }
      try {
        await app.notifications.show(
          now.microsecondsSinceEpoch.remainder(100000),
          'Transaksi berhasil',
          '${transaction.invoice} • ${formatCurrency(transaction.total)}',
        );
      } catch (e) {
        debugPrint('Notifikasi transaksi tidak tersedia: $e');
      }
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
      body: Obx(() {
        final transactions = app.transactionList.toList();
        if (transactions.isEmpty) {
          return const Center(child: Text('Belum ada transaksi'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: transactions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final t = transactions[i];
            final theme = Theme.of(context);
            final colors = theme.colorScheme;
            return Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Get.dialog(
                  AlertDialog(
                    title: Text(t.invoice),
                    scrollable: true,
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...t.items.map(
                          (item) =>
                              Text('${item.productName} ×${item.quantity}'),
                        ),
                        const Divider(),
                        Text('Total ${formatCurrency(t.total)}'),
                        Text('Dibayar ${formatCurrency(t.paid)}'),
                        if (t.paymentMethod == 'Tunai')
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
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.invoice, style: theme.textTheme.titleMedium),
                      Text(formatDate(t.createdAt)),
                      Text('Kasir: ${t.cashierName}'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Chip(
                            label: Text(t.paymentMethod),
                            labelStyle: TextStyle(
                              color: colors.onPrimaryContainer,
                            ),
                            backgroundColor: colors.primaryContainer,
                            side: BorderSide.none,
                          ),
                          Text(
                            formatCurrency(t.total),
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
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
