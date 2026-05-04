import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../models/printer_settings.dart';
import '../models/sale_receipt.dart';
import 'esc_pos_receipt_encoder.dart';
import 'printer_settings_service.dart';
import 'store_settings_service.dart';

class ReceiptPrinterException implements Exception {
  const ReceiptPrinterException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ReceiptPrinterService {
  ReceiptPrinterService(this._settingsService, this._storeSettingsService);

  final PrinterSettingsService _settingsService;
  final StoreSettingsService _storeSettingsService;

  Future<PrinterSettings> getSettings() => _settingsService.getSettings();

  Future<void> saveSettings(PrinterSettings settings) {
    return _settingsService.saveSettings(settings);
  }

  Future<List<BluetoothPrinterDevice>> getPairedBluetoothPrinters() async {
    await _requestBluetoothPermissions();

    if (kIsWeb) {
      return const <BluetoothPrinterDevice>[];
    }

    final enabled = await PrintBluetoothThermal.bluetoothEnabled;
    if (!enabled) {
      throw const ReceiptPrinterException('Bluetooth dang tat');
    }

    final printers = await PrintBluetoothThermal.pairedBluetooths;
    return printers
        .map(
          (printer) => BluetoothPrinterDevice(
            name: printer.name,
            address: printer.macAdress,
          ),
        )
        .toList();
  }

  Future<void> printReceipt(SaleReceipt receipt) async {
    final settings = await _settingsService.getSettings();
    final storeSettings = await _storeSettingsService.getSettings();
    final bytes = EscPosReceiptEncoder(
      settings: settings,
      storeName: storeSettings.displayTitle,
    ).encodeReceipt(receipt);
    await _printBytes(bytes, settings);
  }

  Future<void> printTestReceipt() async {
    final settings = await _settingsService.getSettings();
    final storeSettings = await _storeSettingsService.getSettings();
    final bytes = EscPosReceiptEncoder(
      settings: settings,
      storeName: storeSettings.displayTitle,
    ).encodeTestReceipt();
    await _printBytes(bytes, settings);
  }

  Future<void> _printBytes(List<int> bytes, PrinterSettings settings) async {
    switch (settings.connectionType) {
      case PrinterConnectionType.wifi:
        await _printByWifi(bytes, settings);
      case PrinterConnectionType.bluetooth:
        await _printByBluetooth(bytes, settings);
    }
  }

  Future<void> _printByWifi(List<int> bytes, PrinterSettings settings) async {
    if (!settings.hasWifiTarget) {
      throw const ReceiptPrinterException('Chua cau hinh IP may in WiFi');
    }

    Socket? socket;
    try {
      socket = await Socket.connect(
        settings.wifiIp.trim(),
        settings.wifiPort,
        timeout: const Duration(seconds: 5),
      );
      socket.add(bytes);
      await socket.flush().timeout(const Duration(seconds: 5));
    } on Object catch (error) {
      throw ReceiptPrinterException('Khong in duoc qua WiFi: $error');
    } finally {
      await socket?.close();
    }
  }

  Future<void> _printByBluetooth(
    List<int> bytes,
    PrinterSettings settings,
  ) async {
    if (!settings.hasBluetoothTarget) {
      throw const ReceiptPrinterException('Chua chon may in Bluetooth');
    }

    await _requestBluetoothPermissions();

    final enabled = await PrintBluetoothThermal.bluetoothEnabled;
    if (!enabled) {
      throw const ReceiptPrinterException('Bluetooth dang tat');
    }

    final connected = await PrintBluetoothThermal.connect(
      macPrinterAddress: settings.bluetoothAddress.trim(),
    ).timeout(const Duration(seconds: 10), onTimeout: () => false);

    if (!connected) {
      throw const ReceiptPrinterException(
        'Khong ket noi duoc may in Bluetooth',
      );
    }

    try {
      final success = await PrintBluetoothThermal.writeBytes(
        bytes,
      ).timeout(const Duration(seconds: 10), onTimeout: () => false);
      if (!success) {
        throw const ReceiptPrinterException('May in Bluetooth tu choi du lieu');
      }
    } finally {
      await PrintBluetoothThermal.disconnect;
    }
  }

  Future<void> _requestBluetoothPermissions() async {
    if (kIsWeb || !Platform.isAndroid) {
      return;
    }

    final statuses = await <Permission>[
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.locationWhenInUse,
    ].request();

    final denied = statuses.entries.where((entry) {
      final permission = entry.key;
      final status = entry.value;
      if (permission == Permission.locationWhenInUse) {
        return status.isPermanentlyDenied;
      }
      return status.isDenied || status.isPermanentlyDenied;
    }).toList();

    if (denied.isNotEmpty) {
      throw const ReceiptPrinterException(
        'Chua cap quyen Bluetooth/Nearby devices cho app',
      );
    }
  }
}
