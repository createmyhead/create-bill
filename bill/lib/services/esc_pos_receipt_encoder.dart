import 'dart:convert';

import '../models/cart_item.dart';
import '../models/printer_settings.dart';
import '../models/sale_receipt.dart';
import '../utils/formatters.dart';

class EscPosReceiptEncoder {
  EscPosReceiptEncoder({required this.settings, this.storeName = 'Tạp Hóa'});

  final PrinterSettings settings;
  final String storeName;

  late final int _width = settings.paperWidthChars.clamp(32, 48).toInt();
  final List<int> _bytes = <int>[];

  List<int> encodeReceipt(SaleReceipt receipt) {
    _bytes
      ..clear()
      ..addAll(<int>[0x1B, 0x40]);

    _align(1);
    _bold(true);
    _size(0x11);
    _line(storeName.toUpperCase());
    _size(0x00);
    _bold(false);
    _line('HOA DON BAN HANG');
    _line('');

    _align(0);
    _line('So HD: #${receipt.saleId}');
    _line('Ngay: ${formatDateTime(receipt.createdAt)}');
    _rule();

    for (final item in receipt.items) {
      _writeItem(item);
    }

    _rule();
    _bold(true);
    _line(_twoColumns('TONG', _money(receipt.totalAmount)));
    _bold(false);
    _line('');

    _align(1);
    _line('Cam on quy khach!');
    _line('');
    _line('');
    _line('');
    _cut();

    return List<int>.unmodifiable(_bytes);
  }

  List<int> encodeTestReceipt() {
    final receipt = SaleReceipt(
      saleId: 0,
      createdAt: DateTime.now(),
      totalAmount: 12000,
      items: const <CartItem>[
        CartItem(
          productId: null,
          barcode: '8930000000000',
          name: 'San pham test',
          unitName: 'Hop',
          unitPrice: 12000,
          quantity: 1,
        ),
      ],
    );
    return encodeReceipt(receipt);
  }

  void _writeItem(CartItem item) {
    for (final nameLine in _wrap(_sanitize(item.name), _width)) {
      _line(nameLine);
    }

    final left =
        '${item.quantity} ${_sanitize(item.unitName)} x '
        '${_money(item.unitPrice)}';
    _line(_twoColumns(left, _money(item.lineTotal)));
  }

  String _twoColumns(String left, String right) {
    final cleanLeft = _sanitize(left);
    final cleanRight = _sanitize(right);
    final rightWidth = cleanRight.length;
    final leftWidth = (_width - rightWidth - 1).clamp(1, _width).toInt();
    final shortenedLeft = cleanLeft.length > leftWidth
        ? cleanLeft.substring(0, leftWidth)
        : cleanLeft;
    final spaces = _width - shortenedLeft.length - rightWidth;
    return '$shortenedLeft${' ' * spaces}$cleanRight';
  }

  List<String> _wrap(String value, int width) {
    final words = value.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    final lines = <String>[];
    var current = '';

    for (final word in words) {
      if (word.length > width) {
        if (current.isNotEmpty) {
          lines.add(current);
          current = '';
        }
        for (var start = 0; start < word.length; start += width) {
          final end = (start + width).clamp(0, word.length);
          lines.add(word.substring(start, end));
        }
        continue;
      }

      final candidate = current.isEmpty ? word : '$current $word';
      if (candidate.length <= width) {
        current = candidate;
      } else {
        lines.add(current);
        current = word;
      }
    }

    if (current.isNotEmpty) {
      lines.add(current);
    }

    return lines.isEmpty ? <String>[''] : lines;
  }

  String _money(int value) {
    return formatVnd(value).replaceAll(' VND', '');
  }

  void _line([String value = '']) {
    final normalized = _sanitize(value);
    _bytes
      ..addAll(ascii.encode(normalized))
      ..add(0x0A);
  }

  void _rule() {
    _line('-' * _width);
  }

  void _align(int value) {
    _bytes.addAll(<int>[0x1B, 0x61, value]);
  }

  void _bold(bool enabled) {
    _bytes.addAll(<int>[0x1B, 0x45, enabled ? 1 : 0]);
  }

  void _size(int value) {
    _bytes.addAll(<int>[0x1D, 0x21, value]);
  }

  void _cut() {
    _bytes.addAll(<int>[0x1D, 0x56, 0x42, 0x00]);
  }

  String _sanitize(String value) {
    final withoutMarks = _removeVietnameseMarks(value);
    final buffer = StringBuffer();

    for (final codeUnit in withoutMarks.codeUnits) {
      if (codeUnit >= 32 && codeUnit <= 126) {
        buffer.writeCharCode(codeUnit);
      } else if (codeUnit == 10 || codeUnit == 13 || codeUnit == 9) {
        buffer.write(' ');
      }
    }

    return buffer.toString().trimRight();
  }

  String _removeVietnameseMarks(String value) {
    const from =
        'àáạảãâầấậẩẫăằắặẳẵ'
        'èéẹẻẽêềếệểễ'
        'ìíịỉĩ'
        'òóọỏõôồốộổỗơờớợởỡ'
        'ùúụủũưừứựửữ'
        'ỳýỵỷỹ'
        'đ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴ'
        'ÈÉẸẺẼÊỀẾỆỂỄ'
        'ÌÍỊỈĨ'
        'ÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠ'
        'ÙÚỤỦŨƯỪỨỰỬỮ'
        'ỲÝỴỶỸ'
        'Đ';
    const to =
        'aaaaaaaaaaaaaaaaa'
        'eeeeeeeeeee'
        'iiiii'
        'ooooooooooooooooo'
        'uuuuuuuuuuu'
        'yyyyy'
        'd'
        'AAAAAAAAAAAAAAAAA'
        'EEEEEEEEEEE'
        'IIIII'
        'OOOOOOOOOOOOOOOOO'
        'UUUUUUUUUUU'
        'YYYYY'
        'D';

    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString();
  }
}
