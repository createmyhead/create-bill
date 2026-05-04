import 'package:flutter_test/flutter_test.dart';

import 'package:bill/models/cart_item.dart';
import 'package:bill/models/printer_settings.dart';
import 'package:bill/models/sale_receipt.dart';
import 'package:bill/services/esc_pos_receipt_encoder.dart';
import 'package:bill/utils/formatters.dart';

void main() {
  test('formatVnd formats integer values with VND suffix', () {
    expect(formatVnd(0), '0 VND');
    expect(formatVnd(12000), '12.000 VND');
    expect(formatVnd(1250000), '1.250.000 VND');
  });

  test('EscPosReceiptEncoder creates printable receipt bytes', () {
    final receipt = SaleReceipt(
      saleId: 12,
      totalAmount: 15000,
      createdAt: DateTime(2026, 5, 4, 10, 30),
      items: const [
        CartItem(
          productId: 1,
          barcode: '8930000000000',
          name: 'Sữa hộp',
          unitName: 'Hộp',
          unitPrice: 15000,
          quantity: 1,
        ),
      ],
    );

    final bytes = EscPosReceiptEncoder(
      settings: PrinterSettings.defaults(),
    ).encodeReceipt(receipt);

    expect(bytes, isNotEmpty);
    expect(bytes.first, 0x1B);
    expect(bytes, contains(0x0A));
  });
}
