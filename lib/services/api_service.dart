import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      "http://10.44.158.207:3000";

  static Future<List<dynamic>> getTransactions() async {
    final response = await http.get(
      Uri.parse("$baseUrl/api/transactions"),
    );

    return jsonDecode(response.body);
  }

 static Future<void> addTransaction(
  String merchant,
  double amount,
  String category,
) async {
  await http.post(
    Uri.parse("$baseUrl/api/transactions"),
    headers: {
      "Content-Type": "application/json",
    },
    body: jsonEncode({
      "merchant": merchant, 
      "amount": amount,
      "category": category,
    }),
  );
}
}