import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/product_unit_price.dart';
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
  final List<_UnitPriceControllers> _unitRows = <_UnitPriceControllers>[];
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

    final units = product?.unitPrices;
    if (units == null || units.isEmpty) {
      _unitRows.add(
        _UnitPriceControllers(
          unitName: ProductUnitPrice.defaultUnitName,
          price: '',
        ),
      );
    } else {
      for (final unit in units) {
        _unitRows.add(
          _UnitPriceControllers(
            unitName: unit.unitName,
            price: unit.price.toString(),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    for (final row in _unitRows) {
      row.dispose();
    }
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

  void _addUnitRow() {
    setState(() {
      _unitRows.add(_UnitPriceControllers(unitName: '', price: ''));
    });
  }

  void _removeUnitRow(int index) {
    if (_unitRows.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sản phẩm cần ít nhất một đơn vị giá')),
      );
      return;
    }

    setState(() {
      final row = _unitRows.removeAt(index);
      row.dispose();
    });
  }

  List<ProductUnitPrice>? _collectUnitPrices() {
    final units = <ProductUnitPrice>[];
    final seen = <String>{};

    for (final row in _unitRows) {
      final unitName = row.unitController.text.trim();
      final price = int.tryParse(row.priceController.text.trim());
      if (unitName.isEmpty || price == null || price < 0) {
        return null;
      }

      final key = unitName.toLowerCase();
      if (seen.contains(key)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Đơn vị "$unitName" bị trùng')));
        return null;
      }

      seen.add(key);
      units.add(
        ProductUnitPrice(
          unitName: unitName,
          price: price,
          sortOrder: units.length,
        ),
      );
    }

    return units;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final unitPrices = _collectUnitPrices();
    if (unitPrices == null) {
      return;
    }

    setState(() => _saving = true);

    try {
      final barcode = _barcodeController.text.trim();
      final name = _nameController.text.trim();

      if (_isEditing) {
        await widget.productService.updateProduct(
          id: widget.product!.id!,
          barcode: barcode,
          name: name,
          unitPrices: unitPrices,
        );
      } else {
        final existing = await widget.productService.findLatestProductByBarcode(
          barcode,
        );

        if (existing != null && mounted) {
          final shouldUpdate = await showDialog<bool>(
            context: context,
            builder: (context) {
              final unitLines = existing.unitPrices
                  .map((unit) {
                    return '${unit.unitName}: ${formatVnd(unit.price)}';
                  })
                  .join('\n');

              return AlertDialog(
                title: const Text('Mã vạch/QR đã có'),
                content: Text(
                  '${existing.name}\n$unitLines\n\n'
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
            unitPrices: unitPrices,
          );
        } else {
          await widget.productService.createProduct(
            barcode: barcode,
            name: name,
            unitPrices: unitPrices,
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Giá theo đơn vị',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Thêm đơn vị',
                    onPressed: _addUnitRow,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (var index = 0; index < _unitRows.length; index++) ...[
                _UnitPriceRow(
                  row: _unitRows[index],
                  canRemove: _unitRows.length > 1,
                  onRemove: () => _removeUnitRow(index),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 10),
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

class _UnitPriceControllers {
  _UnitPriceControllers({required String unitName, required String price})
    : unitController = TextEditingController(text: unitName),
      priceController = TextEditingController(text: price);

  final TextEditingController unitController;
  final TextEditingController priceController;

  void dispose() {
    unitController.dispose();
    priceController.dispose();
  }
}

class _UnitPriceRow extends StatelessWidget {
  const _UnitPriceRow({
    required this.row,
    required this.canRemove,
    required this.onRemove,
  });

  final _UnitPriceControllers row;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: TextFormField(
                controller: row.unitController,
                decoration: const InputDecoration(
                  labelText: 'Đơn vị',
                  hintText: 'Lon, lốc, thùng',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nhập đơn vị';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
              child: TextFormField(
                controller: row.priceController,
                decoration: const InputDecoration(
                  labelText: 'Giá',
                  suffixText: 'VND',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final price = int.tryParse(value?.trim() ?? '');
                  if (price == null) {
                    return 'Nhập số';
                  }
                  if (price < 0) {
                    return 'Không âm';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Xóa đơn vị',
              onPressed: canRemove ? onRemove : null,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
