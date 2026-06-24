enum TransactionVerdict { pending, waste, necessary }
enum TransactionSource { gpay, phonepe, manual }

class Transaction {
  final String id;
  final String merchant;
  final double amount;
  final String date;
  final String category;
  TransactionVerdict verdict;
  final TransactionSource source;

  Transaction({
    required this.id,
    required this.merchant,
    required this.amount,
    required this.date,
    required this.category,
    this.verdict = TransactionVerdict.pending,
    required this.source,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'merchant': merchant,
        'amount': amount,
        'date': date,
        'category': category,
        'verdict': verdict.name,
        'source': source.name,
      };

  factory Transaction.fromJson(Map<String, dynamic> j) => Transaction(
        id: j['id'],
        merchant: j['merchant'],
        amount: j['amount'],
        date: j['date'],
        category: j['category'],
        verdict: TransactionVerdict.values.firstWhere((e) => e.name == j['verdict']),
        source: TransactionSource.values.firstWhere((e) => e.name == j['source']),
      );

  static String guessCategory(String merchant) {
    final m = merchant.toLowerCase();
    if (RegExp(r'swiggy|zomato|domino|pizza|burger|kfc|mcdonald|starbucks|cafe|restaurant|food').hasMatch(m)) return 'Food & Dining';
    if (RegExp(r'amazon|flipkart|myntra|nykaa|meesho|shop|store|mart').hasMatch(m)) return 'Shopping';
    if (RegExp(r'ola|uber|rapido|metro|irctc|train|flight|airline|travel').hasMatch(m)) return 'Transport';
    if (RegExp(r'netflix|hotstar|spotify|prime|zee|sony|youtube|game').hasMatch(m)) return 'Entertainment';
    if (RegExp(r'electricity|water|gas|broadband|jio|airtel|vi|bill|recharge').hasMatch(m)) return 'Bills & Utilities';
    if (RegExp(r'hospital|doctor|pharmacy|medicine|health|medical').hasMatch(m)) return 'Health';
    return 'Other';
  }
}

class VaultDeposit {
  final double amount;
  final String reason;
  final String date;

  VaultDeposit({required this.amount, required this.reason, required this.date});

  Map<String, dynamic> toJson() => {'amount': amount, 'reason': reason, 'date': date};
  factory VaultDeposit.fromJson(Map<String, dynamic> j) =>
      VaultDeposit(amount: j['amount'], reason: j['reason'], date: j['date']);
}
