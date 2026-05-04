import 'package:flutter/material.dart';

import '../services/data_share_service.dart';
import '../services/product_service.dart';
import '../services/receipt_printer_service.dart';
import '../services/sale_service.dart';
import '../services/store_settings_service.dart';
import 'data_share_screen.dart';
import 'printer_settings_screen.dart';
import 'products_screen.dart';
import 'sale_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.productService,
    required this.saleService,
    required this.dataShareService,
    required this.receiptPrinterService,
    required this.storeSettingsService,
  });

  final ProductService productService;
  final SaleService saleService;
  final DataShareService dataShareService;
  final ReceiptPrinterService receiptPrinterService;
  final StoreSettingsService storeSettingsService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _shopName = '';
  bool _loadingShopName = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadShopName();
      }
    });
  }

  Future<void> _loadShopName() async {
    try {
      final settings = await widget.storeSettingsService.getSettings();
      if (!mounted) {
        return;
      }
      setState(() {
        _shopName = settings.shopName;
        _loadingShopName = false;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _loadingShopName = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không tải được tên tạp hóa: $error')),
      );
    }
  }

  String get _appTitle {
    final normalizedName = _shopName.trim();
    if (normalizedName.isEmpty) {
      return 'Tạp Hóa';
    }
    return 'Tạp Hóa $normalizedName';
  }

  Future<void> _editShopName() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => _ShopNameDialog(initialName: _shopName),
    );

    if (newName == null) {
      return;
    }

    // Let the dialog route fully settle before saving and rebuilding the app bar.
    await Future<void>.delayed(Duration.zero);

    try {
      await widget.storeSettingsService.saveShopName(newName);
      if (!mounted) {
        return;
      }
      setState(() => _shopName = newName);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã lưu tên tạp hóa')));
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không lưu được tên tạp hóa: $error')),
      );
    }
  }

  Widget _buildSelectedScreen() {
    return switch (_selectedIndex) {
      0 => SaleScreen(
        productService: widget.productService,
        saleService: widget.saleService,
        printerService: widget.receiptPrinterService,
      ),
      1 => ProductsScreen(productService: widget.productService),
      2 => DataShareScreen(dataShareService: widget.dataShareService),
      _ => PrinterSettingsScreen(printerService: widget.receiptPrinterService),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_loadingShopName ? 'Tạp Hóa' : _appTitle),
        actions: [
          IconButton(
            tooltip: 'Đổi tên tạp hóa',
            onPressed: _editShopName,
            icon: const Icon(Icons.edit_location_alt_outlined),
          ),
        ],
      ),
      body: _buildSelectedScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale),
            label: 'Bán hàng',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Sản phẩm',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_copy_outlined),
            selectedIcon: Icon(Icons.folder_copy),
            label: 'Dữ liệu',
          ),
          NavigationDestination(
            icon: Icon(Icons.print_outlined),
            selectedIcon: Icon(Icons.print),
            label: 'Máy in',
          ),
        ],
      ),
    );
  }
}

class _ShopNameDialog extends StatefulWidget {
  const _ShopNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_ShopNameDialog> createState() => _ShopNameDialogState();
}

class _ShopNameDialogState extends State<_ShopNameDialog> {
  late final TextEditingController _controller;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_closing) {
      return;
    }
    _closing = true;
    final value = _controller.text.trim();
    FocusManager.instance.primaryFocus?.unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop(value);
      }
    });
  }

  void _cancel() {
    if (_closing) {
      return;
    }
    _closing = true;
    FocusManager.instance.primaryFocus?.unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tên tạp hóa'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Tên mới',
          prefixIcon: Icon(Icons.storefront),
          helperText: 'Tiêu đề sẽ hiển thị dạng: Tạp Hóa <Tên>',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('Hủy')),
        FilledButton(onPressed: _submit, child: const Text('Lưu')),
      ],
    );
  }
}
