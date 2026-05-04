import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/product_unit_price.dart';
import '../models/sale_receipt.dart';
import '../services/product_service.dart';
import '../services/receipt_printer_service.dart';
import '../services/sale_service.dart';
import '../utils/formatters.dart';
import 'product_form_screen.dart';
import 'scanner_screen.dart';

class SaleScreen extends StatefulWidget {
  const SaleScreen({
    super.key,
    required this.productService,
    required this.saleService,
    required this.printerService,
  });

  final ProductService productService;
  final SaleService saleService;
  final ReceiptPrinterService printerService;

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  final List<CartItem> _items = <CartItem>[];
  bool _completing = false;
  bool _printing = false;
  SaleReceipt? _lastReceipt;

  int get _totalAmount {
    return _items.fold<int>(0, (total, item) => total + item.lineTotal);
  }

  Future<void> _scanAndAdd() async {
    final barcode = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const ScannerScreen(title: 'Quét khi bán hàng'),
      ),
    );

    if (barcode != null) {
      await _addByBarcode(barcode);
    }
  }

  Future<void> _enterBarcodeManually() async {
    final controller = TextEditingController();
    final barcode = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nhập mã vạch hoặc QR'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              labelText: 'Mã vạch hoặc QR',
              prefixIcon: Icon(Icons.qr_code_2),
            ),
            onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(controller.text.trim());
              },
              child: const Text('Tìm'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (barcode != null && barcode.isNotEmpty) {
      await _addByBarcode(barcode);
    }
  }

  Future<void> _addByBarcode(String barcode) async {
    final product = await widget.productService.findLatestProductByBarcode(
      barcode,
    );

    if (product == null) {
      await _handleProductNotFound(barcode);
      return;
    }

    await _addProduct(product);
  }

  Future<void> _addProduct(Product product) async {
    final unit = await _selectProductUnit(product);
    if (unit == null) {
      return;
    }

    final lineKey = '${product.barcode}::${unit.unitName}';
    final index = _items.indexWhere((item) => item.lineKey == lineKey);

    setState(() {
      if (index >= 0) {
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity + 1,
        );
      } else {
        _items.add(CartItem.fromProductUnit(product, unit));
      }
    });
  }

  Future<ProductUnitPrice?> _selectProductUnit(Product product) async {
    if (product.unitPrices.length == 1) {
      return product.unitPrices.first;
    }

    return showDialog<ProductUnitPrice>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text(product.name),
          children: [
            for (final unit in product.unitPrices)
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(unit),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        unit.unitName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      formatVnd(unit.price),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _handleProductNotFound(String barcode) async {
    if (!mounted) {
      return;
    }

    final shouldCreate = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Chưa có sản phẩm'),
          content: Text('Mã vạch/QR $barcode chưa có trong dữ liệu local.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Bỏ qua'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Thêm ngay'),
            ),
          ],
        );
      },
    );

    if (shouldCreate != true || !mounted) {
      return;
    }

    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          productService: widget.productService,
          initialBarcode: barcode,
        ),
      ),
    );

    if (created == true) {
      await _addByBarcode(barcode);
    }
  }

  void _increase(CartItem item) {
    final index = _items.indexWhere((value) => value.lineKey == item.lineKey);
    if (index < 0) {
      return;
    }

    setState(() {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
    });
  }

  void _decrease(CartItem item) {
    final index = _items.indexWhere((value) => value.lineKey == item.lineKey);
    if (index < 0) {
      return;
    }

    setState(() {
      final nextQuantity = _items[index].quantity - 1;
      if (nextQuantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = _items[index].copyWith(quantity: nextQuantity);
      }
    });
  }

  void _remove(CartItem item) {
    setState(() {
      _items.removeWhere((value) => value.lineKey == item.lineKey);
    });
  }

  Future<void> _completeSale() async {
    if (_items.isEmpty || _completing) {
      return;
    }

    setState(() => _completing = true);
    try {
      final receipt = await widget.saleService.completeSale(List.of(_items));
      if (!mounted) {
        return;
      }

      setState(() {
        _lastReceipt = receipt;
        _items.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã hoàn tất đơn #${receipt.saleId}'),
          action: SnackBarAction(
            label: 'In',
            onPressed: () => _printReceipt(receipt),
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không hoàn tất được đơn: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _completing = false);
      }
    }
  }

  Future<void> _printReceipt([SaleReceipt? receipt]) async {
    final targetReceipt = receipt ?? _lastReceipt;
    if (targetReceipt == null || _printing) {
      return;
    }

    setState(() => _printing = true);
    try {
      await widget.printerService.printReceipt(targetReceipt);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã gửi lệnh in đơn #${targetReceipt.saleId}')),
      );
    } on ReceiptPrinterException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không in được hóa đơn: $error')));
    } finally {
      if (mounted) {
        setState(() => _printing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _scanAndAdd,
                          icon: const Icon(Icons.document_scanner),
                          label: const Text('Quét mã'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        tooltip: 'Nhập mã vạch hoặc QR',
                        onPressed: _enterBarcodeManually,
                        icon: const Icon(Icons.keyboard),
                      ),
                    ],
                  ),
                  if (_lastReceipt != null && _items.isEmpty) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _printing ? null : () => _printReceipt(),
                      icon: _printing
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.print),
                      label: Text('In lại đơn #${_lastReceipt!.saleId}'),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: _items.isEmpty
                  ? const _EmptyCart()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                      itemCount: _items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.barcode,
                                            style: textTheme.bodySmall,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Đơn vị: ${item.unitName}',
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Xóa khỏi đơn',
                                      onPressed: () => _remove(item),
                                      icon: const Icon(Icons.close),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(formatVnd(item.unitPrice)),
                                    const Spacer(),
                                    IconButton.filledTonal(
                                      tooltip: 'Giảm',
                                      onPressed: () => _decrease(item),
                                      icon: const Icon(Icons.remove),
                                    ),
                                    SizedBox(
                                      width: 42,
                                      child: Text(
                                        '${item.quantity}',
                                        textAlign: TextAlign.center,
                                        style: textTheme.titleMedium,
                                      ),
                                    ),
                                    IconButton.filledTonal(
                                      tooltip: 'Tăng',
                                      onPressed: () => _increase(item),
                                      icon: const Icon(Icons.add),
                                    ),
                                  ],
                                ),
                                const Divider(height: 18),
                                Row(
                                  children: [
                                    Text(
                                      'Thành tiền',
                                      style: textTheme.bodyMedium,
                                    ),
                                    const Spacer(),
                                    Text(
                                      formatVnd(item.lineTotal),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Tổng tiền', style: textTheme.bodyMedium),
                        const SizedBox(height: 2),
                        Text(
                          formatVnd(_totalAmount),
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _items.isEmpty || _completing
                        ? null
                        : _completeSale,
                    icon: _completing
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: const Text('Hoàn tất'),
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

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.point_of_sale,
              size: 52,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              'Quét sản phẩm để bắt đầu bán hàng',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
