import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import '../db/database_helper.dart';
import '../models/mpesa_transaction.dart';
import 'mpesa_parser.dart';

class SyncService {
  final SmsQuery _query = SmsQuery();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<bool> requestPermissions() async {
    var status = await Permission.sms.status;
    if (status.isDenied) {
      status = await Permission.sms.request();
    }
    return status.isGranted;
  }

  Future<int> syncMpesaMessages() async {
    bool hasPermission = await requestPermissions();
    if (!hasPermission) {
      return 0; // Permission denied
    }

    // Fetch messages from "MPESA"
    List<SmsMessage> messages = await _query.querySms(
      kinds: [SmsQueryKind.inbox],
      address: 'MPESA', // Filter by sender
    );

    int newTransactionsCount = 0;

    for (var msg in messages) {
      if (msg.body != null) {
        // Try parsing the SMS body
        MpesaTransaction? transaction = MpesaParser.parse(msg.body!);
        if (transaction != null) {
          try {
            // Save to DB (unique constraint on receiptCode prevents duplicates)
            await _dbHelper.insertTransaction(transaction);
            newTransactionsCount++;
          } catch (e) {
            // Duplicate or other DB error, safely ignore
          }
        }
      }
    }

    return newTransactionsCount;
  }
}
