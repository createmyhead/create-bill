import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/app_database.dart';
import 'services/data_share_service.dart';
import 'services/printer_settings_service.dart';
import 'services/product_service.dart';
import 'services/receipt_printer_service.dart';
import 'services/sale_service.dart';
import 'services/store_settings_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final appDatabase = AppDatabase.instance;
  final productService = ProductService(appDatabase);
  final saleService = SaleService(appDatabase);
  final dataShareService = DataShareService(productService);
  final printerSettingsService = PrinterSettingsService(appDatabase);
  final storeSettingsService = StoreSettingsService(appDatabase);
  final receiptPrinterService = ReceiptPrinterService(
    printerSettingsService,
    storeSettingsService,
  );

  runApp(
    BillApp(
      productService: productService,
      saleService: saleService,
      dataShareService: dataShareService,
      receiptPrinterService: receiptPrinterService,
      storeSettingsService: storeSettingsService,
    ),
  );
}

class BillApp extends StatelessWidget {
  const BillApp({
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
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tạp Hóa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: HomeScreen(
        productService: productService,
        saleService: saleService,
        dataShareService: dataShareService,
        receiptPrinterService: receiptPrinterService,
        storeSettingsService: storeSettingsService,
      ),
    );
  }
}
