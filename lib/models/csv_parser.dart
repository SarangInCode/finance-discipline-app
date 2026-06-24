import 'transaction.dart';

class CsvParser {
  static List<Transaction> parse(String content, String filename) {
    final lower = filename.toLowerCase();
    final src = lower.contains('gpay') || lower.contains('google')
        ? TransactionSource.gpay
        : lower.contains('phonepe') || lower.contains('phone_pe')
            ? TransactionSource.phonepe
            : TransactionSource.gpay;

    final lines = content
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) return [];

    final headerIdx = lines.indexWhere(
        (l) => l.toLowerCase().contains('amount') || l.toLowerCase().contains('date'));
    final dataLines = headerIdx >= 0 ? lines.sublist(headerIdx + 1) : lines.sublist(1);

    final txns = <Transaction>[];
    for (int i = 0; i < dataLines.length && i < 50; i++) {
      final cols = _splitCsvLine(dataLines[i]);
      if (cols.length < 2) continue;

      double amount = 0;
      String merchant = '';
      String date = '';

      for (final col in cols) {
        final cleaned = col.replaceAll(RegExp(r'[₹,\s]'), '');
        final n = double.tryParse(cleaned);
        if (n != null && n > 0 && n < 1000000 && amount == 0) {
          amount = n;
        } else if (RegExp(r'\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4}').hasMatch(col)) {
          date = col;
        } else if (col.length > 2 && col.length < 60 && !col.startsWith(RegExp(r'^\d'))) {
          if (merchant.isEmpty) merchant = col;
        }
      }

      if (amount > 0) {
        final m = merchant.isNotEmpty ? merchant : 'Transaction ${i + 1}';
        txns.add(Transaction(
          id: '${DateTime.now().millisecondsSinceEpoch}-$i',
          merchant: m,
          amount: amount,
          date: date.isNotEmpty ? date : 'Imported',
          category: Transaction.guessCategory(m),
          source: src,
        ));
      }
    }
    return txns;
  }

  // Handles quoted CSV fields properly
  static List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final c = line[i];
      if (c == '"') {
        inQuotes = !inQuotes;
      } else if (c == ',' && !inQuotes) {
        result.add(buffer.toString().trim());
        buffer.clear();
      } else {
        buffer.write(c);
      }
    }
    result.add(buffer.toString().trim());
    return result;
  }
}
