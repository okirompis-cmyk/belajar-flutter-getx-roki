import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../app/controllers/app_controller.dart';
import '../core/constants/rochis_palette.dart';
import '../core/services/notification_service.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import 'cart_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.onCheckout});
  final VoidCallback onCheckout;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String _search = '';
  String? _category;

  Future<void> _openCart() async {
    FocusScope.of(context).unfocus();
    final checkout = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const CartPage()));
    if (mounted && checkout == true) widget.onCheckout();
  }

  void _editProduct(AppController app, [ProductModel? product]) {
    showDialog<void>(
      context: context,
      builder: (_) => _ProductForm(app: app, original: product),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk'),
        actions: [
          IconButton(
            tooltip: 'Tambah produk',
            onPressed: () => _editProduct(app),
            icon: const Icon(Icons.add),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: Obx(
        () => FloatingActionButton.extended(
          onPressed: _openCart,
          icon: const Icon(Icons.shopping_cart_outlined),
          label: Text('Keranjang (${app.cartItemCount})'),
        ),
      ),
      body: Obx(() {
        final chosenCategory = _category;
        final categories = {
          ...app.categoryList.map((c) => c.name),
          ...app.productList.map((p) => p.category),
        }.toList()..sort();
        final products = app.productList.where((p) {
          return (chosenCategory == null || p.category == chosenCategory) &&
              (p.name.toLowerCase().contains(_search) ||
                  p.sku.toLowerCase().contains(_search));
        }).toList();
        final quantities = {for (final p in products) p.id: app.quantity(p.id)};
        final checkingOut = app.checkingOut;
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  onChanged: (value) =>
                      setState(() => _search = value.trim().toLowerCase()),
                  decoration: const InputDecoration(
                    labelText: 'Cari produk atau SKU',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Semua kategori'),
                      selected: chosenCategory == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final category in categories)
                      ChoiceChip(
                        label: Text(category),
                        selected: chosenCategory == category,
                        onSelected: (selected) => setState(
                          () => _category = selected ? category : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    app.productList.isEmpty
                        ? 'Belum ada produk'
                        : 'Tidak ada produk yang cocok',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 210,
                    mainAxisExtent:
                        164 + MediaQuery.textScalerOf(context).scale(116),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    final stock = p.stock == 0
                        ? 'Stok habis'
                        : 'Stok ${p.stock} ${p.unit}';
                    return Card(
                      key: ValueKey(p.id),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ProductPhoto(photo: p.photoBase64),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  8,
                                  10,
                                  56,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      stock,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: p.stock <= p.minimumStock
                                                ? theme.colorScheme.secondary
                                                : null,
                                          ),
                                    ),
                                    Text(
                                      formatCurrency(p.salePrice),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Material(
                            color: Colors.transparent,
                            child: Semantics(
                              label: 'Edit ${p.name}',
                              child: InkWell(onTap: () => _editProduct(app, p)),
                            ),
                          ),
                          PositionedDirectional(
                            bottom: 4,
                            end: 8,
                            start: 8,
                            child: FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                foregroundColor:
                                    theme.colorScheme.onPrimaryContainer,
                              ),
                              onPressed:
                                  checkingOut || quantities[p.id]! >= p.stock
                                  ? null
                                  : () => app.addToCart(p.id),
                              child: Text(
                                quantities[p.id] == 0
                                    ? 'Pesan'
                                    : 'Pesan (${quantities[p.id]})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            top: 4,
                            end: 4,
                            child: IconButton.filledTonal(
                              tooltip: 'Hapus ${p.name}',
                              style: IconButton.styleFrom(
                                backgroundColor: rochisCream,
                                foregroundColor: rochisRed,
                              ),
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => _deleteProduct(app, p),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      }),
    );
  }

  Future<void> _deleteProduct(AppController app, ProductModel product) async {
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
      await app.deleteProduct(product.id);
    } catch (_) {
      notifyInApp('Gagal', 'Produk tidak dapat dihapus');
    }
  }
}

class ProductPhoto extends StatefulWidget {
  const ProductPhoto({super.key, required this.photo});
  final String? photo;

  @override
  State<ProductPhoto> createState() => _ProductPhotoState();
}

class _ProductPhotoState extends State<ProductPhoto> {
  late Uint8List? _bytes = _decode();

  Uint8List? _decode() {
    final photo = widget.photo;
    if (photo == null) return null;
    try {
      return base64Decode(photo);
    } on FormatException {
      return null;
    }
  }

  @override
  void didUpdateWidget(covariant ProductPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.photo != oldWidget.photo) _bytes = _decode();
  }

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: rochisCream,
      child: Center(child: Icon(Icons.image_outlined, color: rochisRed)),
    );
    final bytes = _bytes;
    if (bytes == null) return placeholder;
    return Image.memory(
      bytes,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class _ProductForm extends StatefulWidget {
  const _ProductForm({required this.app, this.original});
  final AppController app;
  final ProductModel? original;

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.original?.name);
  late final _sku = TextEditingController(text: widget.original?.sku);
  late final _cost = TextEditingController(
    text: widget.original?.costPrice.toString(),
  );
  late final _sale = TextEditingController(
    text: widget.original?.salePrice.toString(),
  );
  late final _stock = TextEditingController(
    text: widget.original?.stock.toString() ?? '0',
  );
  late final _minimum = TextEditingController(
    text: widget.original?.minimumStock.toString() ?? '5',
  );
  late final _unit = TextEditingController(
    text: widget.original?.unit ?? 'pcs',
  );
  late final _categories = {
    ...widget.app.categoryList.map((c) => c.name),
    if (widget.original case final p?) p.category,
    if (widget.app.categoryList.isEmpty) 'Lainnya',
  }.toList();
  late String _category = widget.original?.category ?? _categories.first;
  late String? _photo = widget.original?.photoBase64;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _sku,
      _cost,
      _sale,
      _stock,
      _minimum,
      _unit,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;
      if (await file.length() > 15 * 1024 * 1024) {
        if (mounted) setState(() => _error = 'Pilih foto di bawah 15 MB.');
        return;
      }
      final codec = await ui.instantiateImageCodecWithSize(
        await ui.ImmutableBuffer.fromUint8List(await file.readAsBytes()),
        getTargetSize: (width, height) {
          final scale = math.min(1.0, 320 / math.max(width, height));
          return ui.TargetImageSize(
            width: math.max(1, (width * scale).round()),
            height: math.max(1, (height * scale).round()),
          );
        },
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final data = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (data == null) throw const FormatException();
          // ponytail: thumbnails live in the catalog JSON; move to separate
          // photo storage if large catalogs need full-size images.
          if (mounted) {
            setState(
              () => _photo = base64Encode(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              ),
            );
          }
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Foto tidak bisa dibuka. Coba pilih foto lain.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final original = widget.original;
    final now = DateTime.now();
    final product = ProductModel(
      id: original?.id ?? now.microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      sku: _sku.text.trim(),
      category: _category,
      costPrice: double.parse(_cost.text.trim()),
      salePrice: double.parse(_sale.text.trim()),
      stock: int.parse(_stock.text.trim()),
      unit: _unit.text.trim(),
      minimumStock: int.parse(_minimum.text.trim()),
      photoBase64: _photo,
      createdAt: original?.createdAt ?? now,
      updatedAt: now,
    );
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.app.saveProduct(product);
      if (!mounted) return;
      Navigator.of(context).pop();
      notifyInApp('Berhasil', 'Produk disimpan');
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Produk tidak dapat disimpan. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _numberError(String? input, {required bool integer}) {
    final text = input?.trim() ?? '';
    final value = integer ? int.tryParse(text) : double.tryParse(text);
    return value == null || !value.isFinite || value < 0
        ? 'Nominal tidak valid'
        : null;
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool number = false,
    bool integer = false,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_busy,
      decoration: InputDecoration(labelText: label),
      keyboardType: number
          ? TextInputType.numberWithOptions(decimal: !integer)
          : null,
      validator: (text) {
        if (number) return _numberError(text, integer: integer);
        return required && (text ?? '').trim().isEmpty
            ? '$label wajib diisi'
            : null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.original == null ? 'Tambah Produk' : 'Edit Produk'),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 132,
                  child: ProductPhoto(photo: _photo),
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _pickPhoto,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(_photo == null ? 'Pilih foto' : 'Ganti foto'),
                  ),
                  if (_photo != null)
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _photo = null;
                              _error = null;
                            }),
                      child: const Text('Hapus foto'),
                    ),
                ],
              ),
              _field(_name, 'Nama', required: true),
              _field(_sku, 'SKU'),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Kategori'),
                initialValue: _category,
                isExpanded: true,
                items: [
                  for (final c in _categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: _busy
                    ? null
                    : (value) => _category = value ?? _category,
              ),
              _field(_cost, 'Harga modal', number: true),
              _field(_sale, 'Harga jual', number: true),
              _field(_stock, 'Stok', number: true, integer: true),
              _field(_minimum, 'Stok minimum', number: true, integer: true),
              _field(_unit, 'Satuan', required: true),
            ],
          ),
        ),
      ),
      actions: [
        if (_error case final error?)
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
