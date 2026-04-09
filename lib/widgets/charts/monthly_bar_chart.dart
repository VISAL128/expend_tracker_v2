// widgets/charts/monthly_bar_chart.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/transaction_model.dart';

class MonthlyBarChart extends StatelessWidget {
  final List<TransactionModel> transactions;

  const MonthlyBarChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final data = _buildMonthlyData();

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _maxY(data) * 1.2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final label = rodIndex == 0
                    ? AppColors.income
                    : AppColors.expense;
                return BarTooltipItem(
                  '\$${rod.toY.toStringAsFixed(0)}',
                  GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      data[idx].monthLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.divider,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: data.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.income,
                  color: AppColors.income,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4)),
                ),
                BarChartRodData(
                  toY: e.value.expense,
                  color: AppColors.expense,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4)),
                ),
              ],
              barsSpace: 4,
            );
          }).toList(),
        ),
      ),
    );
  }

  List<_MonthData> _buildMonthlyData() {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final month = DateTime(now.year, now.month - (5 - i));
      final monthTxns = transactions.where((t) =>
          t.date.year == month.year && t.date.month == month.month);
      return _MonthData(
        monthLabel: DateFormat('MMM').format(month),
        income: monthTxns
            .where((t) => t.type == TransactionType.income)
            .fold(0.0, (s, t) => s + t.amount),
        expense: monthTxns
            .where((t) => t.type == TransactionType.expense)
            .fold(0.0, (s, t) => s + t.amount),
      );
    });
  }

  double _maxY(List<_MonthData> data) {
    double max = 0;
    for (final d in data) {
      if (d.income > max) max = d.income;
      if (d.expense > max) max = d.expense;
    }
    return max == 0 ? 100 : max;
  }
}

class _MonthData {
  final String monthLabel;
  final double income;
  final double expense;

  const _MonthData({
    required this.monthLabel,
    required this.income,
    required this.expense,
  });
}
