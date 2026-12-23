import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../app/routes/app_routes.dart';
import '../core/constants/rochis_palette.dart';
import '../core/services/biometric_service.dart';
import '../core/services/notification_service.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import 'cart_page.dart';
import 'inventory_page.dart';
import 'printer_settings_view.dart';
import 'products_page.dart';
import 'transactions_page.dart';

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
                notifyInApp('Validasi', 'Nama dan email wajib valid');
                return;
              }
              if (password.text.length < 6) {
                notifyInApp('Validasi', 'Password minimal 6 karakter');
                return;
              }
              if (password.text != confirm.text) {
                notifyInApp('Validasi', 'Konfirmasi password tidak cocok');
                return;
              }
              try {
                await app.auth.register(
                  name: name.text,
                  email: email.text,
                  password: password.text,
                );
                Get.back();
                notifyInApp('Berhasil', 'Akun berhasil dibuat');
              } catch (e) {
                notifyInApp(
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
  void _select(int tab) {
    FocusScope.of(context).unfocus();
    setState(() => index = tab);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: index,
      children: [
        const DashboardPage(),
        ProductsPage(onCheckout: () => _select(2)),
        CashierPage(onBrowse: () => _select(1)),
        TickerMode(enabled: index == 3, child: const TransactionsPage()),
        const SettingsPage(),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: _select,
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
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _stat(
                      context,
                      'Total stok',
                      '$stock',
                      Icons.warehouse_outlined,
                      iconBackground: rochisGold,
                      onTap: () => Get.toNamed(Routes.inventory),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _stat(
                      context,
                      'Pendapatan',
                      formatCurrency(revenue),
                      Icons.payments_outlined,
                      onTap: () => Get.toNamed(Routes.finance),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LowStockCard(
              products: low,
              onTap: () => Get.toNamed(Routes.inventory),
            ),
            const SizedBox(height: 12),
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
    IconData icon, {
    Color iconBackground = rochisCream,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: iconBackground,
                    child: Icon(icon, size: 20, color: rochisRed),
                  ),
                  if (onTap != null)
                    const Icon(Icons.chevron_right, color: rochisRed),
                ],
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
                    app.reloadCategories();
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
                      app.reloadCategories();
                      if (app.productList.any((p) => p.category == c.name)) {
                        notifyInApp(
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
  const CashierPage({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  final discount = TextEditingController();
  final paid = TextEditingController();
  String method = 'Tunai';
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
        final quantities = {
          for (final p in app.productList) p.id: app.quantity(p.id),
        };
        final products = app.productList
            .where((p) => quantities[p.id]! > 0)
            .toList();
        final processing = app.checkingOut;
        final subtotal = products.fold<double>(
          0,
          (sum, p) => sum + p.salePrice * (quantities[p.id] ?? 0),
        );
        final count = app.cartItemCount;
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
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      products.isEmpty ? 'Keranjang kosong' : 'Pesanan',
                      style: theme.textTheme.titleLarge,
                    ),
                    TextButton.icon(
                      onPressed: processing ? null : widget.onBrowse,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Pilih produk'),
                    ),
                  ],
                ),
              );
            }
            if (i <= products.length) {
              final p = products[i - 1];
              final qty = quantities[p.id] ?? 0;
              return CartItemCard(
                app: app,
                product: p,
                quantity: qty,
                processing: processing,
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
                      iconEnabledColor: rochisRed,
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
                              discountValue,
                              method == 'Tunai' ? paidValue! : total.toDouble(),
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
    double discountValue,
    double paidValue,
  ) async {
    final TransactionModel sale;
    try {
      sale = await app.checkout(
        discount: discountValue,
        paid: paidValue,
        method: method,
      );
    } on StateError catch (e) {
      if (mounted) notifyInApp('Gagal', e.message);
      return;
    } catch (_) {
      if (mounted) notifyInApp('Gagal', 'Transaksi tidak dapat disimpan');
      return;
    }
    if (mounted) {
      discount.clear();
      paid.clear();
      notifyInApp('Berhasil', 'Transaksi tersimpan', withSound: false);
    }
    await app.notifications.show(
      sale.createdAt.microsecondsSinceEpoch.remainder(100000),
      'Transaksi berhasil',
      '${sale.invoice} • ${formatCurrency(sale.total)}',
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<void> _manageAccess(AppController app, {bool? biometric}) async {
    final user = app.currentUser.value;
    if (user == null) return;
    var password = '';
    var busy = false;
    String? error;
    final code = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => PopScope(
          canPop: !busy,
          child: AlertDialog(
            title: Text(
              biometric == null
                  ? 'Buat kode pemulihan'
                  : 'Konfirmasi kata sandi',
            ),
            scrollable: true,
            content: Column(
              children: [
                Text(
                  biometric == null
                      ? 'Kode baru menggantikan kode lama. Simpan di tempat aman di luar aplikasi.'
                      : biometric
                      ? 'Semua biometrik yang terdaftar di perangkat ini dapat membuka akun ${user.email}. Aktifkan hanya di perangkat pribadi.'
                      : 'Nonaktifkan masuk dengan biometrik untuk akun ini.',
                ),
                const SizedBox(height: 12),
                TextField(
                  enabled: !busy,
                  obscureText: true,
                  onChanged: (value) => password = value,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi saat ini',
                    errorText: error,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        update(() {
                          busy = true;
                          error = null;
                        });
                        try {
                          if (app.auth.login(user.email, password)?.id !=
                              user.id) {
                            throw StateError('Kata sandi salah.');
                          }
                          if (biometric == true &&
                              !await Get.find<BiometricService>().verify(
                                'Verifikasi biometrik untuk mengaktifkan masuk ke Kasir ROCHIS.',
                              ))
                            return;
                          if (!context.mounted ||
                              app.currentUser.value?.id != user.id)
                            return;
                          String? result;
                          if (biometric == null) {
                            result = await app.auth.createRecoveryCode(
                              user,
                              password,
                            );
                          } else {
                            await app.auth.setBiometric(
                              user,
                              password,
                              biometric,
                            );
                          }
                          if (context.mounted) Navigator.pop(context, result);
                        } on StateError catch (e) {
                          if (context.mounted) update(() => error = e.message);
                        } catch (_) {
                          if (context.mounted)
                            update(
                              () => error = 'Tidak dapat menyimpan. Coba lagi.',
                            );
                        } finally {
                          if (context.mounted) update(() => busy = false);
                        }
                      },
                child: Text(busy ? 'Memproses…' : 'Konfirmasi'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (code == null) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Simpan kode pemulihan'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Kode hanya ditampilkan sekali. Simpan di tempat aman. Jangan bagikan.',
            ),
            const SizedBox(height: 12),
            SelectableText(code),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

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
            ListTile(
              leading: const Icon(Icons.print_outlined),
              title: const Text('Pengaturan Printer'),
              subtitle: const Text('Printer struk thermal 58 mm'),
              onTap: () => PrinterSettingsView.open(context),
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
            if (app.currentUser.value case final user?) ...[
              SwitchListTile(
                value: app.auth.biometricUser()?.id == user.id,
                onChanged: (enabled) => _manageAccess(app, biometric: enabled),
                secondary: const Icon(Icons.fingerprint),
                title: const Text('Masuk dengan biometrik'),
                subtitle: const Text(
                  'Gunakan sidik jari atau biometrik perangkat.',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.key_outlined),
                title: const Text('Buat kode pemulihan'),
                subtitle: const Text('Simpan sebelum lupa kata sandi.'),
                onTap: () => _manageAccess(app),
              ),
            ],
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
