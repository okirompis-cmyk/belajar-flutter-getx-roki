import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../core/constants/rochis_palette.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import 'inventory_page.dart' show productCode;

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Pesanan')),
      body: SafeArea(
        child: Obx(() {
          final items = [
            for (final product in app.productList)
              if (app.quantity(product.id) case final quantity
                  when quantity > 0)
                (product: product, quantity: quantity),
          ];
          final processing = app.checkingOut;
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Keranjang kosong'),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Pilih produk'),
                  ),
                ],
              ),
            );
          }
          final subtotal = items.fold<double>(
            0,
            (sum, item) => sum + item.product.salePrice * item.quantity,
          );
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return CartItemCard(
                      app: app,
                      product: item.product,
                      quantity: item.quantity,
                      processing: processing,
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Subtotal (${app.cartItemCount} item): ${formatCurrency(subtotal)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: processing
                          ? null
                          : () => Navigator.of(context).pop(true),
                      icon: const Icon(Icons.point_of_sale),
                      label: const Text('Lanjut ke Kasir'),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class CartItemCard extends StatelessWidget {
  const CartItemCard({
    super.key,
    required this.app,
    required this.product,
    required this.quantity,
    required this.processing,
  });

  final AppController app;
  final ProductModel product;
  final int quantity;
  final bool processing;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(p.name),
              subtitle: Text(
                '${productCode(p)} • ${formatCurrency(p.salePrice)}\nStok ${p.stock} ${p.unit}',
              ),
              isThreeLine: true,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    color: rochisRed,
                    tooltip: 'Kurangi ${p.name}',
                    onPressed: processing
                        ? null
                        : () => app.removeFromCart(p.id),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$quantity', semanticsLabel: '$quantity dipilih'),
                  IconButton(
                    color: rochisRed,
                    tooltip: 'Tambah ${p.name}',
                    onPressed: processing || quantity >= p.stock
                        ? null
                        : () => app.addToCart(p.id),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  IconButton(
                    color: rochisRed,
                    tooltip: 'Hapus ${p.name} dari pesanan',
                    onPressed: processing
                        ? null
                        : () => app.removeFromCart(p.id, all: true),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
