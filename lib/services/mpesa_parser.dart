import '../models/mpesa_transaction.dart';
import 'package:intl/intl.dart';

class MpesaParser {
  // Common date format in Mpesa messages: D/M/YY at HH:MM AM/PM
  // e.g., 12/3/26 at 1:30 PM
  
  static MpesaTransaction? parse(String message) {
    if (message.isEmpty) return null;

    // Default values
    String receiptCode = '';
    double amount = 0.0;
    double transactionCost = 0.0;
    String type = 'Unknown';
    DateTime date = DateTime.now();
    String counterparty = 'Unknown';

    // 1. Extract Receipt Code (usually starts the message: 10 chars, alphanumeric)
    final codeMatch = RegExp(r'^([A-Z0-9]{10})').firstMatch(message);
    if (codeMatch != null) {
      receiptCode = codeMatch.group(1)!;
    } else {
      return null; // Not a valid Mpesa message if no code
    }

    // 2. Extract Date (e.g., on 12/3/26 at 1:30 PM)
    final dateMatch = RegExp(r'on\s+(\d{1,2}/\d{1,2}/\d{2})\s+at\s+(\d{1,2}:\d{2}\s+[AP]M)').firstMatch(message);
    if (dateMatch != null) {
      try {
        final dateStr = '${dateMatch.group(1)} ${dateMatch.group(2)}';
        // Format: d/M/yy h:mm a
        date = DateFormat('d/M/yy h:mm a').parse(dateStr);
      } catch (e) {
        // Keep default if parsing fails
      }
    }

    // 3. Extract Transaction Cost
    final costMatch = RegExp(r'Transaction cost,?\s+(?:Ksh\.?|KSh)\s*([\d,]+\.\d{2})').firstMatch(message);
    if (costMatch != null) {
      transactionCost = double.tryParse(costMatch.group(1)!.replaceAll(',', '')) ?? 0.0;
    }

    // Determine Type and Extract Amount & Counterparty logically
    
    // Type: Received
    if (message.contains('You have received')) {
      type = 'Received';
      final match = RegExp(r'You have received (?:Ksh\.?|KSh)\s*([\d,]+\.\d{2}) from ([A-Z\s]+(?:\d+)?)').firstMatch(message);
      if (match != null) {
        amount = double.tryParse(match.group(1)!.replaceAll(',', '')) ?? 0.0;
        counterparty = match.group(2)!.trim();
      }
    } 
    // Type: Sent (Send Money)
    else if (message.contains('sent to')) {
      type = 'Sent';
      final match = RegExp(r'(?:Ksh\.?|KSh)\s*([\d,]+\.\d{2}) sent to ([A-Z\s]+(?:\d+)?) for account').firstMatch(message);
      if (match != null) {
        amount = double.tryParse(match.group(1)!.replaceAll(',', '')) ?? 0.0;
        counterparty = match.group(2)!.trim();
      } else {
         // Alternative sent format
         final altMatch = RegExp(r'(?:Ksh\.?|KSh)\s*([\d,]+\.\d{2}) sent to (.*?)\s+(?:on|Transaction|New)').firstMatch(message);
         if (altMatch != null) {
           amount = double.tryParse(altMatch.group(1)!.replaceAll(',', '')) ?? 0.0;
           counterparty = altMatch.group(2)!.trim();
         }
      }
    }
    // Type: Paybill / Buy Goods
    else if (message.contains('paid to')) {
      type = 'Paybill';
      final match = RegExp(r'(?:Ksh\.?|KSh)\s*([\d,]+\.\d{2}) paid to (.*?)\.\s+on').firstMatch(message);
      if (match != null) {
        amount = double.tryParse(match.group(1)!.replaceAll(',', '')) ?? 0.0;
        counterparty = match.group(2)!.trim();
      }
    }
    // Type: Withdraw
    else if (message.contains('Withdraw')) {
       type = 'Withdraw';
       final match = RegExp(r'Withdraw (?:Ksh\.?|KSh)\s*([\d,]+\.\d{2}) from ([A-Za-z0-9\s]+(?:Agent|ATM)?)\.?\s+New').firstMatch(message);
       if (match != null) {
         amount = double.tryParse(match.group(1)!.replaceAll(',', '')) ?? 0.0;
         counterparty = match.group(2)!.trim();
       }
    }
    else if (message.contains('bought airtime')) {
       type = 'Airtime';
       final match = RegExp(r'bought\s+(?:Ksh\.?|KSh)\s*([\d,]+\.\d{2})\s+of airtime').firstMatch(message);
       if (match != null) {
         amount = double.tryParse(match.group(1)!.replaceAll(',', '')) ?? 0.0;
         counterparty = 'Safaricom Airtime';
       }
    }

    if (receiptCode.isNotEmpty && amount > 0) {
      return MpesaTransaction(
        receiptCode: receiptCode,
        amount: amount,
        transactionCost: transactionCost,
        type: type,
        date: date,
        counterparty: counterparty,
        rawSms: message,
      );
    }
    return null; // Could not correctly parse amount and code
  }
}
