import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../utils/formatters.dart';
import 'scanner_screen.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({
    super.key,
    required this.productService,
    this.product,
    this.initialBarcode,
  });

  final ProductService productService;
  final Product? product;
  final String? initialBarcode;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _barcodeController;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  bool _saving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _barcodeController = TextEditingController(
      text: product?.barcode ?? widget.initialBarcode ?? '',
    );
    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final barcode = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const ScannerScreen(title: 'Quét mã sản phẩm'),
      ),
    );

    if (barcode != null) {
      _barcodeController.text = barcode;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);

    try {
      final barcode = _barcodeController.text.trim();
      final name = _nameController.text.trim();
      final price = int.parse(_priceController.text.trim());

      if (_isEditing) {
        await widget.productService.updateProduct(
          id: widget.product!.id!,
          barcode: barcode,
          name: name,
          price: price,
        );
      } else {
        final existing = await widget.productService.findLatestProductByBarcode(
          barcode,
        );

        if (existing != null && mounted) {
          final shouldUpdate = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Mã vạch/QR đã có'),
                content: Text(
                  '${existing.name}\n${formatVnd(existing.price)}\n\n'
                  'Bạn muốn cập nhật sản phẩm này không?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Hủy'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Cập nhật'),
                  ),
                ],
              );
            },
          );

          if (shouldUpdate != true) {
            return;
          }

          await widget.productService.updateProduct(
            id: existing.id!,
            barcode: barcode,
            name: name,
            price: price,
          );
        } else {
          await widget.productService.createProduct(
            barcode: barcode,
            name: name,
            price: price,
          );
        }
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không lưu được sản phẩm: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Sửa sản phẩm' : 'Thêm sản phẩm'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _barcodeController,
                decoration: InputDecoration(
                  labelText: 'Mã vạch hoặc QR',
                  prefixIcon: const Icon(Icons.qr_code_2),
                  suffixIcon: IconButton(
                    tooltip: 'Quét mã',
                    onPressed: _scanBarcode,
                    icon: const Icon(Icons.document_scanner),
                  ),
                ),
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nhập mã vạch hoặc QR';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên sản phẩm',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nhập tên sản phẩm';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Giá bán',
                  prefixIcon: Icon(Icons.payments_outlined),
                  suffixText: 'VND',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final price = int.tryParse(value?.trim() ?? '');
                  if (price == null) {
                    return 'Nhập giá bằng số';
                  }
                  if (price < 0) {
                    return 'Giá không được âm';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_saving ? 'Đang lưu' : 'Lưu sản phẩm'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
