class MpesaTransaction {
  final int? id;
  final String receiptCode; // e.g., PK12XYZ
  final double amount;
  final double transactionCost;
  final String type; // Sent, Received, Paybill, BuyGoods, Withdraw, Deposit
  final DateTime date;
  final String counterparty; // e.g., John Doe, KPLC
  final String rawSms;

  MpesaTransaction({
    this.id,
    required this.receiptCode,
    required this.amount,
    required this.transactionCost,
    required this.type,
    required this.date,
    required this.counterparty,
    required this.rawSms,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'receiptCode': receiptCode,
      'amount': amount,
      'transactionCost': transactionCost,
      'type': type,
      'date': date.toIso8601String(),
      'counterparty': counterparty,
      'rawSms': rawSms,
    };
  }

  factory MpesaTransaction.fromMap(Map<String, dynamic> map) {
    return MpesaTransaction(
      id: map['id'],
      receiptCode: map['receiptCode'],
      amount: map['amount'],
      transactionCost: map['transactionCost'],
      type: map['type'],
      date: DateTime.parse(map['date']),
      counterparty: map['counterparty'],
      rawSms: map['rawSms'],
    );
  }

  @override
  String toString() {
    return 'MpesaTransaction{id: $id, receiptCode: $receiptCode, amount: $amount, type: $type, date: $date, counterparty: $counterparty}';
  }
}
