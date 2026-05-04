import 'package:flutter/material.dart';

import '../models/printer_settings.dart';
import '../services/receipt_printer_service.dart';

class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({super.key, required this.printerService});

  final ReceiptPrinterService printerService;

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();

  PrinterConnectionType _connectionType = PrinterConnectionType.wifi;
  String _bluetoothName = '';
  String _bluetoothAddress = '';
  int _paperWidthChars = 32;
  bool _loading = true;
  bool _saving = false;
  bool _loadingBluetooth = false;
  bool _printingTest = false;
  List<BluetoothPrinterDevice> _bluetoothDevices = <BluetoothPrinterDevice>[];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _loading = true);
    try {
      final settings = await widget.printerService.getSettings();
      if (!mounted) {
        return;
      }

      setState(() {
        _connectionType = settings.connectionType;
        _ipController.text = settings.wifiIp;
        _portController.text = settings.wifiPort.toString();
        _bluetoothName = settings.bluetoothName;
        _bluetoothAddress = settings.bluetoothAddress;
        _paperWidthChars = settings.paperWidthChars;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
      _showMessage('Không tải được cấu hình máy in: $error');
    }
  }

  Future<void> _loadBluetoothDevices() async {
    setState(() => _loadingBluetooth = true);
    try {
      final devices = await widget.printerService.getPairedBluetoothPrinters();
      if (!mounted) {
        return;
      }

      setState(() => _bluetoothDevices = devices);
      if (devices.isEmpty) {
        _showMessage('Chưa tìm thấy máy Bluetooth đã ghép đôi');
      }
    } on ReceiptPrinterException catch (error) {
      _showMessage(error.message);
    } on Object catch (error) {
      _showMessage('Không đọc được máy Bluetooth: $error');
    } finally {
      if (mounted) {
        setState(() => _loadingBluetooth = false);
      }
    }
  }

  Future<void> _save() async {
    final port = int.tryParse(_portController.text.trim()) ?? 9100;
    final settings = PrinterSettings(
      connectionType: _connectionType,
      wifiIp: _ipController.text.trim(),
      wifiPort: port,
      bluetoothName: _bluetoothName,
      bluetoothAddress: _bluetoothAddress,
      paperWidthChars: _paperWidthChars,
    );

    if (settings.connectionType == PrinterConnectionType.wifi &&
        !settings.hasWifiTarget) {
      _showMessage('Nhập IP máy in WiFi trước khi lưu');
      return;
    }

    if (settings.connectionType == PrinterConnectionType.bluetooth &&
        !settings.hasBluetoothTarget) {
      _showMessage('Chọn máy in Bluetooth trước khi lưu');
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.printerService.saveSettings(settings);
      _showMessage('Đã lưu cấu hình máy in');
    } on Object catch (error) {
      _showMessage('Không lưu được cấu hình: $error');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _printTest() async {
    setState(() => _printingTest = true);
    try {
      await _save();
      await widget.printerService.printTestReceipt();
      _showMessage('Đã gửi lệnh in thử');
    } on ReceiptPrinterException catch (error) {
      _showMessage(error.message);
    } on Object catch (error) {
      _showMessage('Không in thử được: $error');
    } finally {
      if (mounted) {
        setState(() => _printingTest = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Máy in hóa đơn', style: textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Hỗ trợ máy in nhiệt ESC/POS qua WiFi hoặc Bluetooth đã ghép đôi.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            SegmentedButton<PrinterConnectionType>(
              segments: const [
                ButtonSegment(
                  value: PrinterConnectionType.wifi,
                  icon: Icon(Icons.wifi),
                  label: Text('WiFi'),
                ),
                ButtonSegment(
                  value: PrinterConnectionType.bluetooth,
                  icon: Icon(Icons.bluetooth),
                  label: Text('Bluetooth'),
                ),
              ],
              selected: <PrinterConnectionType>{_connectionType},
              onSelectionChanged: (value) {
                setState(() => _connectionType = value.first);
              },
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<int>(
              initialValue: _paperWidthChars,
              decoration: const InputDecoration(
                labelText: 'Khổ giấy',
                prefixIcon: Icon(Icons.receipt_long),
              ),
              items: const [
                DropdownMenuItem(value: 32, child: Text('58mm - 32 ký tự')),
                DropdownMenuItem(value: 48, child: Text('80mm - 48 ký tự')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _paperWidthChars = value);
                }
              },
            ),
            const SizedBox(height: 18),
            if (_connectionType == PrinterConnectionType.wifi)
              _WifiSettings(
                ipController: _ipController,
                portController: _portController,
              )
            else
              _BluetoothSettings(
                selectedName: _bluetoothName,
                selectedAddress: _bluetoothAddress,
                devices: _bluetoothDevices,
                loading: _loadingBluetooth,
                onRefresh: _loadBluetoothDevices,
                onSelected: (device) {
                  setState(() {
                    _bluetoothName = device.name;
                    _bluetoothAddress = device.address;
                  });
                },
              ),
            const SizedBox(height: 18),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Gợi ý: máy in WiFi thường dùng port 9100. '
                  'Với Bluetooth, hãy ghép đôi máy in trong cài đặt Android trước.',
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: const Text('Lưu cấu hình'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _printingTest ? null : _printTest,
              icon: _printingTest
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.print),
              label: const Text('In thử'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WifiSettings extends StatelessWidget {
  const _WifiSettings({
    required this.ipController,
    required this.portController,
  });

  final TextEditingController ipController;
  final TextEditingController portController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: ipController,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'IP máy in',
            hintText: '192.168.1.50',
            prefixIcon: Icon(Icons.router),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: portController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Port',
            hintText: '9100',
            prefixIcon: Icon(Icons.settings_ethernet),
          ),
        ),
      ],
    );
  }
}

class _BluetoothSettings extends StatelessWidget {
  const _BluetoothSettings({
    required this.selectedName,
    required this.selectedAddress,
    required this.devices,
    required this.loading,
    required this.onRefresh,
    required this.onSelected,
  });

  final String selectedName;
  final String selectedAddress;
  final List<BluetoothPrinterDevice> devices;
  final bool loading;
  final VoidCallback onRefresh;
  final ValueChanged<BluetoothPrinterDevice> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: loading ? null : onRefresh,
          icon: loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          label: const Text('Tải máy đã ghép đôi'),
        ),
        if (selectedAddress.isNotEmpty) ...[
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.bluetooth_connected),
            title: Text(selectedName.isEmpty ? 'Máy đã chọn' : selectedName),
            subtitle: Text(selectedAddress),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        RadioGroup<String>(
          groupValue: selectedAddress,
          onChanged: (address) {
            final device = devices.where((item) {
              return item.address == address;
            }).firstOrNull;
            if (device != null) {
              onSelected(device);
            }
          },
          child: Column(
            children: [
              for (final device in devices)
                RadioListTile<String>(
                  value: device.address,
                  title: Text(
                    device.name.isEmpty ? 'Máy in Bluetooth' : device.name,
                  ),
                  subtitle: Text(device.address),
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
