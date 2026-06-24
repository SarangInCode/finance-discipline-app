import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'transaction.dart';

class AppState extends ChangeNotifier {
  List<Transaction> allTransactions = [];
  List<Transaction> reviewQueue = [];
  List<VaultDeposit> vaultDeposits = [];
  double vaultTotal = 0;

  AppState() {
    _load();
  }

  List<Transaction> get reviewed => allTransactions.where((t) => t.verdict != TransactionVerdict.pending).toList();
  List<Transaction> get wasteTransactions => allTransactions.where((t) => t.verdict == TransactionVerdict.waste).toList();
  double get totalWaste => wasteTransactions.fold(0, (s, t) => s + t.amount);
  double get totalSpend => reviewed.fold(0, (s, t) => s + t.amount);
  int get disciplineScore {
    if (reviewed.isEmpty) return 78;
    final nec = reviewed.where((t) => t.verdict == TransactionVerdict.necessary).length;
    return ((nec / reviewed.length) * 100).round().clamp(0, 100);
  }

  void importTransactions(List<Transaction> txns) {
    reviewQueue.addAll(txns);
    allTransactions.addAll(txns);
    _save();
    notifyListeners();
  }

  void swipeTransaction(Transaction t, bool isWaste) {
    t.verdict = isWaste ? TransactionVerdict.waste : TransactionVerdict.necessary;
    reviewQueue.removeWhere((x) => x.id == t.id);
    if (isWaste) {
      final punishment = (t.amount * 0.1).roundToDouble();
      vaultTotal += punishment;
      vaultDeposits.add(VaultDeposit(
        amount: punishment,
        reason: '${t.merchant} marked wasteful',
        date: t.date,
      ));
    }
    _save();
    notifyListeners();
  }

  Map<String, double> get categoryTotals {
    final map = <String, double>{};
    for (final t in reviewed) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  Map<String, int> get sourceCounts {
    final map = <String, int>{};
    for (final t in allTransactions) {
      map[t.source.name] = (map[t.source.name] ?? 0) + 1;
    }
    return map;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('transactions', jsonEncode(allTransactions.map((t) => t.toJson()).toList()));
    prefs.setString('deposits', jsonEncode(vaultDeposits.map((d) => d.toJson()).toList()));
    prefs.setDouble('vaultTotal', vaultTotal);
    final reviewIds = reviewQueue.map((t) => t.id).toList();
    prefs.setString('reviewIds', jsonEncode(reviewIds));
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final txnJson = prefs.getString('transactions');
    if (txnJson != null) {
      final list = jsonDecode(txnJson) as List;
      allTransactions = list.map((j) => Transaction.fromJson(j)).toList();
    }
    final depJson = prefs.getString('deposits');
    if (depJson != null) {
      final list = jsonDecode(depJson) as List;
      vaultDeposits = list.map((j) => VaultDeposit.fromJson(j)).toList();
    }
    vaultTotal = prefs.getDouble('vaultTotal') ?? 0;
    final reviewIds = prefs.getString('reviewIds');
    if (reviewIds != null) {
      final ids = jsonDecode(reviewIds) as List;
      reviewQueue = allTransactions.where((t) => ids.contains(t.id)).toList();
    }
    notifyListeners();
  }

  void loadDemoData() {
    final demo = [
      Transaction(id: 'd1', merchant: 'Swiggy', amount: 485, date: '15 Jan', category: 'Food & Dining', source: TransactionSource.gpay),
      Transaction(id: 'd2', merchant: 'Jio Recharge', amount: 299, date: '15 Jan', category: 'Bills & Utilities', source: TransactionSource.gpay),
      Transaction(id: 'd3', merchant: 'Amazon Shopping', amount: 1299, date: '16 Jan', category: 'Shopping', source: TransactionSource.gpay),
      Transaction(id: 'd4', merchant: 'Uber Ride', amount: 180, date: '16 Jan', category: 'Transport', source: TransactionSource.phonepe),
      Transaction(id: 'd5', merchant: 'Netflix', amount: 649, date: '17 Jan', category: 'Entertainment', source: TransactionSource.phonepe),
      Transaction(id: 'd6', merchant: 'Dominos Pizza', amount: 420, date: '17 Jan', category: 'Food & Dining', source: TransactionSource.gpay),
      Transaction(id: 'd7', merchant: 'IRCTC Train Ticket', amount: 750, date: '18 Jan', category: 'Transport', source: TransactionSource.gpay),
      Transaction(id: 'd8', merchant: 'Zomato Order', amount: 350, date: '18 Jan', category: 'Food & Dining', source: TransactionSource.phonepe),
      Transaction(id: 'd9', merchant: 'Electricity Bill', amount: 1200, date: '19 Jan', category: 'Bills & Utilities', source: TransactionSource.gpay),
      Transaction(id: 'd10', merchant: 'Myntra Purchase', amount: 899, date: '19 Jan', category: 'Shopping', source: TransactionSource.phonepe),
      Transaction(id: 'd11', merchant: 'Rapido Bike', amount: 60, date: '20 Jan', category: 'Transport', source: TransactionSource.phonepe),
      Transaction(id: 'd12', merchant: 'Starbucks Coffee', amount: 340, date: '20 Jan', category: 'Food & Dining', source: TransactionSource.gpay),
    ];
    importTransactions(demo);
  }
}
