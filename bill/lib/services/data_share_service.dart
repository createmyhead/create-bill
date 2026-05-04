import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart' as selector;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' as share;

import '../models/data_import_result.dart';
import '../models/product.dart';
import 'product_service.dart';

class DataFileException implements Exception {
  const DataFileException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DataShareService {
  DataShareService(this._productService);

  static const fileType = 'bill_product_data';
  static const schemaVersion = 1;

  final ProductService _productService;

  Future<File> exportProductData() async {
    final products = await _productService.getCurrentProducts();
    final exportedAt = DateTime.now();
    final payload = <String, Object?>{
      'fileType': fileType,
      'schemaVersion': schemaVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'products': products.map((product) => product.toShareJson()).toList(),
    };

    final directory = await getTemporaryDirectory();
    final fileName = 'bill-products-${_fileTimestamp(exportedAt)}.billdata';
    final file = File(p.join(directory.path, fileName));
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    return file;
  }

  Future<share.ShareResult> shareProductData(File file) {
    return share.SharePlus.instance.share(
      share.ShareParams(
        text: 'File data san pham tap hoa',
        files: <share.XFile>[
          share.XFile(
            file.path,
            mimeType: 'application/json',
            name: p.basename(file.path),
          ),
        ],
      ),
    );
  }

  Future<DataImportResult?> pickAndImportProductData() async {
    const typeGroup = selector.XTypeGroup(
      label: 'Bill data',
      extensions: <String>['billdata', 'json'],
      mimeTypes: <String>['application/json'],
    );

    final picked = await selector.openFile(
      acceptedTypeGroups: <selector.XTypeGroup>[typeGroup],
    );

    if (picked == null) {
      return null;
    }

    return importProductData(File(picked.path));
  }

  Future<DataImportResult> importProductData(File file) async {
    final content = await file.readAsString();
    final decoded = jsonDecode(content);

    if (decoded is! Map<String, Object?>) {
      throw const DataFileException('File data khong dung dinh dang');
    }

    if (decoded['fileType'] != fileType) {
      throw const DataFileException('File khong phai data cua ung dung');
    }

    if (decoded['schemaVersion'] != schemaVersion) {
      throw const DataFileException('Phien ban file chua duoc ho tro');
    }

    final rawProducts = decoded['products'];
    if (rawProducts is! List) {
      throw const DataFileException('File khong co danh sach san pham');
    }

    final products = <Product>[];
    var invalid = 0;
    for (final raw in rawProducts) {
      if (raw is! Map) {
        invalid++;
        continue;
      }

      try {
        products.add(Product.fromShareJson(Map<String, Object?>.from(raw)));
      } on FormatException {
        invalid++;
      } on TypeError {
        invalid++;
      }
    }

    return _productService.mergeProducts(products, invalidCount: invalid);
  }

  String _fileTimestamp(DateTime value) {
    String twoDigits(int number) => number.toString().padLeft(2, '0');

    return [
      value.year.toString(),
      twoDigits(value.month),
      twoDigits(value.day),
      '${twoDigits(value.hour)}${twoDigits(value.minute)}',
    ].join('-');
  }
}
