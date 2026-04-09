// widgets/charts/category_pie_chart.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';

class CategoryPieChart extends StatefulWidget {
  final List<TransactionModel> transactions;
  final List<CategoryModel> categories;

  const CategoryPieChart({
    super.key,
    required this.transactions,
    required this.categories,
  });

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final data = _buildData();
    if (data.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Icon(Icons.pie_chart_outline, size: 48, color: AppColors.textSecondary)),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response?.touchedSection == null) {
                      _touchedIndex = -1;
                      return;
                    }
                    _touchedIndex =
                        response!.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              sections: data.asMap().entries.map((e) {
                final isTouched = e.key == _touchedIndex;
                final radius = isTouched ? 60.0 : 50.0;
                return PieChartSectionData(
                  value: e.value.amount,
                  color: e.value.color,
                  radius: radius,
                  title: '${(e.value.percent * 100).toStringAsFixed(0)}%',
                  titleStyle: GoogleFonts.poppins(
                    fontSize: isTouched ? 13 : 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  badgeWidget: isTouched
                      ? Text(e.value.icon, style: const TextStyle(fontSize: 18))
                      : null,
                  badgePositionPercentageOffset: 1.2,
                );
              }).toList(),
              centerSpaceRadius: 48,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildLegend(data),
      ],
    );
  }

  Widget _buildLegend(List<_PieData> data) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: data.map((d) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: d.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '${d.icon} ${d.name}',
              style: GoogleFonts.notoSansKhmer(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  List<_PieData> _buildData() {
    final expenses = widget.transactions
        .where((t) => t.type == TransactionType.expense);
    final total = expenses.fold(0.0, (s, t) => s + t.amount);
    if (total == 0) return [];

    final Map<String, double> byCategory = {};
    for (final t in expenses) {
      byCategory[t.categoryId] =
          (byCategory[t.categoryId] ?? 0) + t.amount;
    }

    final colors = AppColors.categoryColors;
    int colorIdx = 0;

    return byCategory.entries.map((e) {
      final cat = widget.categories.where((c) => c.id == e.key).firstOrNull;
      final color = cat != null
          ? Color(cat.color)
          : colors[colorIdx++ % colors.length];
      return _PieData(
        name: cat?.nameKh ?? e.key,
        icon: cat?.icon ?? '💳',
        amount: e.value,
        percent: e.value / total,
        color: color,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }
}

class _PieData {
  final String name;
  final String icon;
  final double amount;
  final double percent;
  final Color color;

  const _PieData({
    required this.name,
    required this.icon,
    required this.amount,
    required this.percent,
    required this.color,
  });
}
