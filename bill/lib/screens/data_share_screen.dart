import 'package:flutter/material.dart';

import '../models/data_import_result.dart';
import '../services/data_share_service.dart';

class DataShareScreen extends StatefulWidget {
  const DataShareScreen({super.key, required this.dataShareService});

  final DataShareService dataShareService;

  @override
  State<DataShareScreen> createState() => _DataShareScreenState();
}

class _DataShareScreenState extends State<DataShareScreen> {
  bool _busy = false;
  DataImportResult? _lastImportResult;

  Future<void> _exportAndShare() async {
    setState(() => _busy = true);
    try {
      final file = await widget.dataShareService.exportProductData();
      await widget.dataShareService.shareProductData(file);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã tạo file ${file.uri.pathSegments.last}')),
      );
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không chia sẻ được file: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _importFile() async {
    setState(() => _busy = true);
    try {
      final result = await widget.dataShareService.pickAndImportProductData();
      if (!mounted) {
        return;
      }

      if (result == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã hủy chọn file')));
      } else {
        setState(() => _lastImportResult = result);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã nhập ${result.changed} sản phẩm')),
        );
      }
    } on DataFileException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không nhập được file: $error')));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Chia sẻ dữ liệu', style: textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Xuất file sản phẩm từ máy này hoặc nhập file .billdata từ người dùng khác.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _busy ? null : _exportAndShare,
              icon: const Icon(Icons.ios_share),
              label: const Text('Xuất và chia sẻ file'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : _importFile,
              icon: const Icon(Icons.file_open),
              label: const Text('Nhập file data'),
            ),
            if (_busy) ...[
              const SizedBox(height: 18),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 22),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.merge_type, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Luật khi trùng mã vạch/QR',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Nếu local và file có cùng mã vạch/QR, app so sánh thời gian tạo. '
                      'Sản phẩm có thời gian tạo mới hơn sẽ được dùng cho tên và giá.',
                    ),
                  ],
                ),
              ),
            ),
            if (_lastImportResult != null) ...[
              const SizedBox(height: 16),
              _ImportResultCard(result: _lastImportResult!),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImportResultCard extends StatelessWidget {
  const _ImportResultCard({required this.result});

  final DataImportResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kết quả nhập gần nhất',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            _ResultRow(label: 'Tổng dòng trong file', value: result.totalItems),
            _ResultRow(label: 'Thêm mới', value: result.added),
            _ResultRow(label: 'Cập nhật', value: result.updated),
            _ResultRow(label: 'Bỏ qua', value: result.skipped),
            _ResultRow(label: 'Không hợp lệ', value: result.invalid),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
