import 'package:flutter_test/flutter_test.dart';

import 'package:bill/utils/formatters.dart';

void main() {
  test('formatVnd formats integer values with VND suffix', () {
    expect(formatVnd(0), '0 VND');
    expect(formatVnd(12000), '12.000 VND');
    expect(formatVnd(1250000), '1.250.000 VND');
  });
}
