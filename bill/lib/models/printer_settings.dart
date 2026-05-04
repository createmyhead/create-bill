enum PrinterConnectionType {
  wifi,
  bluetooth;

  String get storageValue => name;

  static PrinterConnectionType fromStorageValue(String? value) {
    return PrinterConnectionType.values.firstWhere(
      (type) => type.storageValue == value,
      orElse: () => PrinterConnectionType.wifi,
    );
  }
}

class PrinterSettings {
  const PrinterSettings({
    required this.connectionType,
    required this.wifiIp,
    required this.wifiPort,
    required this.bluetoothName,
    required this.bluetoothAddress,
    required this.paperWidthChars,
  });

  factory PrinterSettings.defaults() {
    return const PrinterSettings(
      connectionType: PrinterConnectionType.wifi,
      wifiIp: '',
      wifiPort: 9100,
      bluetoothName: '',
      bluetoothAddress: '',
      paperWidthChars: 32,
    );
  }

  final PrinterConnectionType connectionType;
  final String wifiIp;
  final int wifiPort;
  final String bluetoothName;
  final String bluetoothAddress;
  final int paperWidthChars;

  bool get hasWifiTarget => wifiIp.trim().isNotEmpty && wifiPort > 0;

  bool get hasBluetoothTarget => bluetoothAddress.trim().isNotEmpty;

  PrinterSettings copyWith({
    PrinterConnectionType? connectionType,
    String? wifiIp,
    int? wifiPort,
    String? bluetoothName,
    String? bluetoothAddress,
    int? paperWidthChars,
  }) {
    return PrinterSettings(
      connectionType: connectionType ?? this.connectionType,
      wifiIp: wifiIp ?? this.wifiIp,
      wifiPort: wifiPort ?? this.wifiPort,
      bluetoothName: bluetoothName ?? this.bluetoothName,
      bluetoothAddress: bluetoothAddress ?? this.bluetoothAddress,
      paperWidthChars: paperWidthChars ?? this.paperWidthChars,
    );
  }

  factory PrinterSettings.fromMap(Map<String, Object?> map) {
    return PrinterSettings(
      connectionType: PrinterConnectionType.fromStorageValue(
        map['connection_type'] as String?,
      ),
      wifiIp: map['wifi_ip'] as String? ?? '',
      wifiPort: map['wifi_port'] as int? ?? 9100,
      bluetoothName: map['bluetooth_name'] as String? ?? '',
      bluetoothAddress: map['bluetooth_address'] as String? ?? '',
      paperWidthChars: map['paper_width_chars'] as int? ?? 32,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': 1,
      'connection_type': connectionType.storageValue,
      'wifi_ip': wifiIp.trim(),
      'wifi_port': wifiPort,
      'bluetooth_name': bluetoothName.trim(),
      'bluetooth_address': bluetoothAddress.trim(),
      'paper_width_chars': paperWidthChars,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}

class BluetoothPrinterDevice {
  const BluetoothPrinterDevice({required this.name, required this.address});

  final String name;
  final String address;
}
