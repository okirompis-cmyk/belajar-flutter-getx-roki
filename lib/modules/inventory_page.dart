import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../core/constants/rochis_palette.dart';
import '../core/services/notification_service.dart';
import '../data/models/models.dart';
import 'products_page.dart';

String productCode(ProductModel p) =>
    p.sku.trim().isEmpty ? 'ID ${p.id}' : 'SKU ${p.sku}';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Stok')),
      body: Obx(() {
        final products = app.productList.toList();
        final codeCounts = <(String, String), int>{};
        for (final p in products) {
          final key = (p.name.trim().toLowerCase(), p.sku.trim().toLowerCase());
          codeCounts.update(key, (count) => count + 1, ifAbsent: () => 1);
        }
        if (products.isEmpty) {
          return const Center(child: Text('Belum ada produk'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final p = products[i];
            final key = (
              p.name.trim().toLowerCase(),
              p.sku.trim().toLowerCase(),
            );
            final code = p.sku.trim().isNotEmpty && codeCounts[key]! > 1
                ? '${productCode(p)} • ID ${p.id}'
                : productCode(p);
            return Card(
              key: ValueKey(p.id),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _thumbnail(p),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text('${p.category} • $code'),
                              Text(
                                'Stok ${p.stock} ${p.unit} • Minimum ${p.minimumStock}',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Wrap(
                        spacing: 4,
                        children: [
                          IconButton.outlined(
                            style: IconButton.styleFrom(
                              foregroundColor: rochisRed,
                            ),
                            tooltip: 'Kurangi stok ${p.name} ($code)',
                            onPressed: p.stock == 0
                                ? null
                                : () => _adjust(app, p.id, -1),
                            icon: const Icon(Icons.remove),
                          ),
                          IconButton.filledTonal(
                            style: IconButton.styleFrom(
                              foregroundColor: rochisRed,
                              backgroundColor: rochisGold,
                            ),
                            tooltip: 'Tambah stok ${p.name} ($code)',
                            onPressed: () => _adjust(app, p.id, 1),
                            icon: const Icon(Icons.add),
                          ),
                        ],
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

  Future<void> _adjust(AppController app, String id, int delta) async {
    try {
      await app.adjustStock(id, delta);
    } catch (_) {
      notifyInApp('Gagal', 'Stok tidak dapat disimpan');
    }
  }
}

class LowStockCard extends StatelessWidget {
  const LowStockCard({super.key, required this.products, required this.onTap});
  final Iterable<ProductModel> products;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = <String, List<ProductModel>>{};
    for (final p in products) {
      groups.putIfAbsent(p.category, () => []).add(p);
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Icons.shelves, color: rochisRed),
            title: const Text('Stok menipis'),
            subtitle: groups.isEmpty
                ? const Text('Tidak ada produk dengan stok menipis')
                : null,
            trailing: const Icon(Icons.chevron_right, color: rochisRed),
            onTap: onTap,
          ),
          for (final category in groups.keys.toList()..sort()) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(category, style: theme.textTheme.titleSmall),
            ),
            for (final p in groups[category]!)
              ListTile(
                leading: _thumbnail(p, size: 44),
                title: Text(p.name),
                subtitle: Text(
                  p.stock == 0
                      ? 'Stok habis • ${productCode(p)}'
                      : 'Sisa ${p.stock} ${p.unit} • ${productCode(p)}',
                ),
                onTap: onTap,
              ),
          ],
        ],
      ),
    );
  }
}

Widget _thumbnail(ProductModel p, {double size = 56}) => ClipRRect(
  borderRadius: BorderRadius.circular(8),
  child: SizedBox.square(
    dimension: size,
    child: ProductPhoto(photo: p.photoBase64),
  ),
);
