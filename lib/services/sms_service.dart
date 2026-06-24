import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'api_service.dart';

class SmsService {

  Future<void> readSms() async {

    SmsQuery query = SmsQuery();

    List<SmsMessage> messages =
        await query.getAllSms;

    print(
      "TOTAL SMS: ${messages.length}",
    );

    for (var sms in messages.take(20)) {

      print(
        "SMS: ${sms.body}",
      );
    }

    for (var sms in messages) {

      final body = sms.body ?? "";

      if (body
              .toLowerCase()
              .contains("debited") ||

          body
              .toLowerCase()
              .contains("credited")) {

        print(
          "BANK SMS FOUND: $body",
        );

        final amountRegex =
            RegExp(
          r'debited by (\d+(\.\d+)?)',
        );

        final amountMatch =
            amountRegex.firstMatch(
          body,
        );

        final merchantRegex =
            RegExp(
          r'trf to (.*?) Refno',
        );

        final merchantMatch =
            merchantRegex.firstMatch(
          body,
        );

        if (amountMatch != null &&
            merchantMatch != null) {

          final amount =
              double.parse(
            amountMatch.group(1)!,
          );

          final merchant =
              merchantMatch.group(1)!;

          print(
            "AMOUNT: $amount",
          );

          print(
            "MERCHANT: $merchant",
          );

          await ApiService
              .addTransaction(

            merchant,

            amount,

            "Transfer",
          );

          print(
            "SAVED TO BACKEND",
          );
        }
      }
    }
  }
}