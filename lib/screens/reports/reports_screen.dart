// screens/reports/reports_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/charts/category_pie_chart.dart';
import '../../widgets/charts/monthly_bar_chart.dart';

enum _Period { daily, weekly, monthly, custom }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  _Period   _period    = _Period.monthly;
  DateTime  _reference = DateTime.now(); // anchor for daily/weekly/monthly nav
  DateTime? _customFrom;
  DateTime? _customTo;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Date range helpers ────────────────────────────────────────────────────

  DateTimeRange get _range {
    final now = DateTime.now();
    switch (_period) {
      case _Period.daily:
        final d = _reference;
        return DateTimeRange(
          start: DateTime(d.year, d.month, d.day),
          end:   DateTime(d.year, d.month, d.day, 23, 59, 59),
        );
      case _Period.weekly:
        // Week containing _reference (Mon–Sun)
        final mon = _reference.subtract(Duration(days: _reference.weekday - 1));
        final sun = mon.add(const Duration(days: 6));
        return DateTimeRange(
          start: DateTime(mon.year, mon.month, mon.day),
          end:   DateTime(sun.year, sun.month, sun.day, 23, 59, 59),
        );
      case _Period.monthly:
        return DateTimeRange(
          start: DateTime(_reference.year, _reference.month, 1),
          end:   DateTime(_reference.year, _reference.month + 1, 0, 23, 59, 59),
        );
      case _Period.custom:
        if (_customFrom != null && _customTo != null) {
          return DateTimeRange(
            start: DateTime(_customFrom!.year, _customFrom!.month, _customFrom!.day),
            end:   DateTime(_customTo!.year,   _customTo!.month,   _customTo!.day, 23, 59, 59),
          );
        }
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end:   now,
        );
    }
  }

  String get _rangeLabel {
    final r = _range;
    switch (_period) {
      case _Period.daily:
        return DateFormat('dd MMM yyyy').format(r.start);
      case _Period.weekly:
        return '${DateFormat('dd MMM').format(r.start)} – ${DateFormat('dd MMM yyyy').format(r.end)}';
      case _Period.monthly:
        return DateFormat('MMMM yyyy').format(r.start);
      case _Period.custom:
        if (_customFrom == null || _customTo == null) return AppStrings.selectPeriod;
        return '${DateFormat('dd MMM').format(_customFrom!)} – ${DateFormat('dd MMM yyyy').format(_customTo!)}';
    }
  }

  bool get _canGoNext {
    final now = DateTime.now();
    switch (_period) {
      case _Period.daily:
        return _reference.isBefore(DateTime(now.year, now.month, now.day));
      case _Period.weekly:
        final mon = _reference.subtract(Duration(days: _reference.weekday - 1));
        final nextMon = mon.add(const Duration(days: 7));
        return nextMon.isBefore(DateTime(now.year, now.month, now.day));
      case _Period.monthly:
        return !(_reference.year == now.year && _reference.month == now.month);
      case _Period.custom:
        return false;
    }
  }

  void _prev() {
    setState(() {
      switch (_period) {
        case _Period.daily:
          _reference = _reference.subtract(const Duration(days: 1));
        case _Period.weekly:
          _reference = _reference.subtract(const Duration(days: 7));
        case _Period.monthly:
          _reference = DateTime(_reference.year, _reference.month - 1);
        case _Period.custom:
          break;
      }
    });
  }

  void _next() {
    if (!_canGoNext) return;
    setState(() {
      switch (_period) {
        case _Period.daily:
          _reference = _reference.add(const Duration(days: 1));
        case _Period.weekly:
          _reference = _reference.add(const Duration(days: 7));
        case _Period.monthly:
          _reference = DateTime(_reference.year, _reference.month + 1);
        case _Period.custom:
          break;
      }
    });
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: (_customFrom != null && _customTo != null)
          ? DateTimeRange(start: _customFrom!, end: _customTo!)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 30)),
              end: now,
            ),
      builder: (context, child) => Theme(
        data: Theme.of(context),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _customFrom = picked.start;
        _customTo   = picked.end;
      });
    }
  }

  List<TransactionModel> _filterTxns(List<TransactionModel> all) {
    final r = _range;
    return all
        .where((t) =>
            !t.date.isBefore(r.start) && !t.date.isAfter(r.end))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          AppStrings.reports,
          style: GoogleFonts.battambang(fontWeight: FontWeight.w700),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.battambang(fontWeight: FontWeight.w700),
          unselectedLabelStyle:
              GoogleFonts.battambang(fontWeight: FontWeight.w400),
          indicatorColor: cs.primary,
          indicatorWeight: 3,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurfaceVariant,
          tabs: [
            Tab(text: AppStrings.chartTab),
            Tab(text: AppStrings.summaryTab),
          ],
        ),
      ),
      body: Consumer2<TransactionProvider, CategoryProvider>(
        builder: (context, txnProvider, catProvider, _) {
          final filtered = _filterTxns(txnProvider.transactions);
          final income   = filtered
              .where((t) => t.type == TransactionType.income)
              .fold(0.0, (s, t) => s + t.amount);
          final expense  = filtered
              .where((t) => t.type == TransactionType.expense)
              .fold(0.0, (s, t) => s + t.amount);
          final savings  = income - expense;

          return Column(
            children: [
              // ── Period filter chips ────────────────────────
              _PeriodChips(
                current: _period,
                onChanged: (p) => setState(() {
                  _period    = p;
                  _reference = DateTime.now();
                }),
                cs: cs,
              ),

              // ── Navigator bar ──────────────────────────────
              _PeriodNavigator(
                label: _rangeLabel,
                canGoNext: _canGoNext,
                isCustom: _period == _Period.custom,
                cs: cs,
                onPrev: _prev,
                onNext: _next,
                onPickRange: _pickCustomRange,
              ),

              // ── KPI strip ──────────────────────────────────
              _KpiStrip(income: income, expense: expense, savings: savings, cs: cs),

              const SizedBox(height: 4),

              // ── Tabs ───────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _ChartTab(
                      monthTxns: filtered,
                      allTxns: txnProvider.transactions,
                      catProvider: catProvider,
                      cs: cs,
                    ),
                    _SummaryTab(
                      monthTxns: filtered,
                      catProvider: catProvider,
                      cs: cs,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Period chips ──────────────────────────────────────────────────────────────

class _PeriodChips extends StatelessWidget {
  final _Period     current;
  final void Function(_Period) onChanged;
  final ColorScheme cs;

  const _PeriodChips({
    required this.current,
    required this.onChanged,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (_Period.daily,   AppStrings.daily),
      (_Period.weekly,  AppStrings.weekly),
      (_Period.monthly, AppStrings.monthly),
      (_Period.custom,  AppStrings.custom),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: items.map((item) {
          final selected = current == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: selected ? cs.primary : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.$2,
                  style: GoogleFonts.battambang(
                    fontSize: 12,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected ? cs.onPrimary : cs.onSurface,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Period navigator ──────────────────────────────────────────────────────────

class _PeriodNavigator extends StatelessWidget {
  final String       label;
  final bool         canGoNext;
  final bool         isCustom;
  final ColorScheme  cs;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onPickRange;

  const _PeriodNavigator({
    required this.label,
    required this.canGoNext,
    required this.isCustom,
    required this.cs,
    required this.onPrev,
    required this.onNext,
    required this.onPickRange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          if (!isCustom)
            IconButton(
              icon: Icon(Icons.chevron_left_outlined, color: cs.primary),
              onPressed: onPrev,
            )
          else
            const SizedBox(width: 8),

          Expanded(
            child: isCustom
                ? GestureDetector(
                    onTap: onPickRange,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.date_range_outlined, 
                            size: 16, color: cs.primary),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                : Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),

          if (!isCustom)
            IconButton(
              icon: Icon(
                Icons.chevron_right_outlined,
                color: canGoNext ? cs.primary : cs.outlineVariant,
              ),
              onPressed: canGoNext ? onNext : null,
            )
          else
            TextButton(
              onPressed: onPickRange,
              child: Text(
                AppStrings.custom,
                style: GoogleFonts.battambang(fontSize: 12, color: cs.primary),
              ),
            ),
        ],
      ),
    );
  }
}

// ── KPI strip ─────────────────────────────────────────────────────────────────

class _KpiStrip extends StatelessWidget {
  final double      income;
  final double      expense;
  final double      savings;
  final ColorScheme cs;

  const _KpiStrip({
    required this.income,
    required this.expense,
    required this.savings,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          _KpiCard(
            label: AppStrings.income,
            amount: income,
            color: AppColors.income,
            icon: Icons.arrow_upward_outlined,
            cs: cs,
          ),
          const SizedBox(width: 8),
          _KpiCard(
            label: AppStrings.expense,
            amount: expense,
            color: AppColors.expense,
            icon: Icons.arrow_downward_outlined,
            cs: cs,
          ),
          const SizedBox(width: 8),
          _KpiCard(
            label: AppStrings.remaining,
            amount: savings,
            color: savings >= 0 ? cs.primary : AppColors.expense,
            icon: Icons.savings_outlined,
            cs: cs,
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String      label;
  final double      amount;
  final Color       color;
  final IconData    icon;
  final ColorScheme cs;

  const _KpiCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(height: 4),
            Text(
              '\$${amount.abs().toStringAsFixed(0)}',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.battambang(
                fontSize: 9,
                color: cs.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Chart tab ─────────────────────────────────────────────────────────────────

class _ChartTab extends StatelessWidget {
  final List<TransactionModel> monthTxns;
  final List<TransactionModel> allTxns;
  final CategoryProvider       catProvider;
  final ColorScheme            cs;

  const _ChartTab({
    required this.monthTxns,
    required this.allTxns,
    required this.catProvider,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    if (monthTxns.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_outlined, size: 64, color: cs.outlineVariant),
            const SizedBox(height: 12),
            Text(
              AppStrings.noDataForPeriod,
              style: GoogleFonts.battambang(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: AppStrings.categoryBreakdown, cs: cs),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.all(16),
            child: CategoryPieChart(
              transactions: monthTxns,
              categories: catProvider.categories,
            ),
          ),

          const SizedBox(height: 20),

          _SectionTitle(title: AppStrings.spendingTrend, cs: cs),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                MonthlyBarChart(transactions: allTxns),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Legend(color: AppColors.income, label: AppStrings.income),
                    const SizedBox(width: 20),
                    _Legend(color: AppColors.expense, label: AppStrings.expense),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Summary tab ───────────────────────────────────────────────────────────────

class _SummaryTab extends StatelessWidget {
  final List<TransactionModel> monthTxns;
  final CategoryProvider       catProvider;
  final ColorScheme            cs;

  const _SummaryTab({
    required this.monthTxns,
    required this.catProvider,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    if (monthTxns.isEmpty) {
      return Center(
        child: Text(
          AppStrings.noDataForPeriod,
          style: GoogleFonts.battambang(color: cs.onSurfaceVariant),
        ),
      );
    }

    final Map<String, double> byCategory = {};
    for (final t in monthTxns.where((t) => t.type == TransactionType.expense)) {
      byCategory[t.categoryId] = (byCategory[t.categoryId] ?? 0) + t.amount;
    }

    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalExpense = sorted.fold(0.0, (s, e) => s + e.value);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: sorted.length,
      itemBuilder: (_, i) {
        final entry = sorted[i];
        final cat   = catProvider.getById(entry.key);
        final pct   = totalExpense > 0 ? entry.value / totalExpense : 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(cat?.icon ?? '💳',
                      style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cat?.nameKh ?? AppStrings.catOther,
                          style: GoogleFonts.battambang(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          '${(pct * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${entry.value.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.expense,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 4,
                  backgroundColor: cs.surfaceContainerHighest,
                  valueColor: const AlwaysStoppedAnimation(AppColors.expense),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String      title;
  final ColorScheme cs;
  const _SectionTitle({required this.title, required this.cs});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: GoogleFonts.battambang(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: cs.onSurface,
        ),
      );
}

class _Legend extends StatelessWidget {
  final Color  color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.battambang(fontSize: 12)),
        ],
      );
}
