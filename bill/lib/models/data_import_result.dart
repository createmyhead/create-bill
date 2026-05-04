class DataImportResult {
  const DataImportResult({
    required this.totalItems,
    required this.added,
    required this.updated,
    required this.skipped,
    required this.invalid,
  });

  final int totalItems;
  final int added;
  final int updated;
  final int skipped;
  final int invalid;

  int get changed => added + updated;
}
