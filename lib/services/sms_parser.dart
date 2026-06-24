class ParsedTransaction {

  final double amount;
  final String merchant;
  final String type;

  ParsedTransaction({
    required this.amount,
    required this.merchant,
    required this.type,
  });
}