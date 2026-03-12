import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/mpesa_transaction.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  final List<MpesaTransaction> transactions;

  const DashboardScreen({Key? key, required this.transactions}) : super(key: key);

  double _calculateTotal(String type) {
    if (transactions.isEmpty) return 0.0;
    return transactions
        .where((t) => t.type == type)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double _calculateTotalFees() {
    if (transactions.isEmpty) return 0.0;
    return transactions.fold(0.0, (sum, item) => sum + item.transactionCost);
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(locale: 'en_KE', symbol: 'KES ');
    final totalIn = _calculateTotal('Received');
    final totalOut = _calculateTotal('Sent') + _calculateTotal('Paybill') + _calculateTotal('BuyGoods') + _calculateTotal('Withdraw');
    final totalFees = _calculateTotalFees();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Summary',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMain,
            ),
          ),
          const SizedBox(height: 20),
          _buildSummaryCard(
            title: 'Money In',
            amount: formatCurrency.format(totalIn),
            color: AppTheme.primaryAccent,
            icon: Icons.arrow_downward_rounded,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Money Out',
                  amount: formatCurrency.format(totalOut),
                  color: AppTheme.secondaryAccent,
                  icon: Icons.arrow_upward_rounded,
                  isSmall: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Total Fees',
                  amount: formatCurrency.format(totalFees),
                  color: AppTheme.feeAccent,
                  icon: Icons.money_off_rounded,
                  isSmall: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text(
            'Cash Flow',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMain,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(child: _buildChart(totalIn, totalOut)),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String amount,
    required Color color,
    required IconData icon,
    bool isSmall = false,
  }) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 16 : 24),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppTheme.textSub,
                  fontSize: isSmall ? 14 : 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: isSmall ? 20 : 28),
              ),
            ],
          ),
          SizedBox(height: isSmall ? 12 : 16),
          Text(
            amount,
            style: TextStyle(
              color: AppTheme.textMain,
              fontSize: isSmall ? 20 : 32,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(double totalIn, double totalOut) {
    if (totalIn == 0 && totalOut == 0) {
      return const Center(child: Text("No data to chart yet.", style: TextStyle(color: AppTheme.textSub)));
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (totalIn > totalOut ? totalIn : totalOut) * 1.2,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0:
                      return const Padding(padding: EdgeInsets.only(top: 8.0), child: Text('Income', style: TextStyle(color: AppTheme.textSub, fontWeight: FontWeight.bold)));
                    case 1:
                      return const Padding(padding: EdgeInsets.only(top: 8.0), child: Text('Expense', style: TextStyle(color: AppTheme.textSub, fontWeight: FontWeight.bold)));
                    default:
                      return const Text('');
                  }
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppTheme.textSub.withOpacity(0.1),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: totalIn,
                  color: AppTheme.primaryAccent,
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: totalOut,
                  color: AppTheme.secondaryAccent,
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
