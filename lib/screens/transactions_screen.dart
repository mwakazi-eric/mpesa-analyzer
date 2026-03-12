import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mpesa_transaction.dart';
import '../theme/app_theme.dart';

class TransactionsScreen extends StatelessWidget {
  final List<MpesaTransaction> transactions;

  const TransactionsScreen({Key? key, required this.transactions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(
        child: Text(
          "No M-Pesa transactions found.",
          style: TextStyle(color: AppTheme.textSub, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final bool isIncome = tx.type == 'Received'; // Simplified logic: consider Received as only income type
        final Color typeColor = isIncome ? AppTheme.primaryAccent : AppTheme.secondaryAccent;
        final IconData typeIcon = isIncome ? Icons.arrow_downward : Icons.arrow_upward;

        final formatCurrency = NumberFormat.currency(locale: 'en_KE', symbol: 'KES ');
        final dateFormat = DateFormat('MMM d, yyyy • hh:mm a');

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(typeIcon, color: typeColor, size: 24),
            ),
            title: Text(
              tx.counterparty.isEmpty ? tx.type : tx.counterparty,
              style: const TextStyle(
                color: AppTheme.textMain,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '${dateFormat.format(tx.date)}\nCode: ${tx.receiptCode} • Fee: ${tx.transactionCost}',
                style: const TextStyle(color: AppTheme.textSub, fontSize: 13, height: 1.4),
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isIncome ? '+' : '-'}${formatCurrency.format(tx.amount)}',
                  style: TextStyle(
                    color: typeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tx.type,
                    style: const TextStyle(
                      color: AppTheme.textSub,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
