import 'package:flutter/material.dart';

import '../services/data_share_service.dart';
import '../services/product_service.dart';
import '../services/receipt_printer_service.dart';
import '../services/sale_service.dart';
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
  });

  final ProductService productService;
  final SaleService saleService;
  final DataShareService dataShareService;
  final ReceiptPrinterService receiptPrinterService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late final List<Widget?> _screens;

  @override
  void initState() {
    super.initState();
    _screens = <Widget?>[null, null, null, null];
    _ensureScreen(0);
  }

  void _ensureScreen(int index) {
    if (_screens[index] != null) {
      return;
    }

    _screens[index] = switch (index) {
      0 => SaleScreen(
        key: const PageStorageKey<String>('sale'),
        productService: widget.productService,
        saleService: widget.saleService,
        printerService: widget.receiptPrinterService,
      ),
      1 => ProductsScreen(
        key: const PageStorageKey<String>('products'),
        productService: widget.productService,
      ),
      2 => DataShareScreen(
        key: const PageStorageKey<String>('data-share'),
        dataShareService: widget.dataShareService,
      ),
      _ => PrinterSettingsScreen(
        key: const PageStorageKey<String>('printer-settings'),
        printerService: widget.receiptPrinterService,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tạp hoá local')),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens
            .map((screen) => screen ?? const SizedBox.shrink())
            .toList(growable: false),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _ensureScreen(index);
            _selectedIndex = index;
          });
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
