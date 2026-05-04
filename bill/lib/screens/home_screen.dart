import 'package:flutter/material.dart';

import '../services/data_share_service.dart';
import '../services/product_service.dart';
import '../services/sale_service.dart';
import 'data_share_screen.dart';
import 'products_screen.dart';
import 'sale_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.productService,
    required this.saleService,
    required this.dataShareService,
  });

  final ProductService productService;
  final SaleService saleService;
  final DataShareService dataShareService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      SaleScreen(
        productService: widget.productService,
        saleService: widget.saleService,
      ),
      ProductsScreen(productService: widget.productService),
      DataShareScreen(dataShareService: widget.dataShareService),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Tạp hoá local')),
      body: IndexedStack(index: _selectedIndex, children: screens),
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
        ],
      ),
    );
  }
}
