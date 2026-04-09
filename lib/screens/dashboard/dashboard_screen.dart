// screens/dashboard/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/category_provider.dart';
import '../../models/transaction_model.dart';
import '../../widgets/animations/fade_slide_in.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/sheets/transaction_detail_sheet.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    if (auth.userId == null) return;
    await Future.wait([
      context.read<TransactionProvider>().fetchAll(auth.userId!),
      context.read<CategoryProvider>().fetchAll(auth.userId!),
    ]);
  }

  String _greeting() {
    // final h = DateTime.now().hour;
    // if (h < 12) return 'Good morning';
    // if (h < 17) return 'Good afternoon';
    // return 'Good evening';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final cs   = Theme.of(context).colorScheme;
    final seed = context.watch<ThemeProvider>().seedColor;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      body: Consumer<TransactionProvider>(
        builder: (context, txnProvider, _) {
          return RefreshIndicator(
            onRefresh: _loadData,
            color: cs.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ── Sticky header ──────────────────────────────────────────
                SliverAppBar(
                  pinned: true,
                  floating: false,
                  backgroundColor: cs.surface,
                  surfaceTintColor: Colors.transparent,
                  scrolledUnderElevation: 0.5,
                  toolbarHeight: 64,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting(),
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        AppStrings.appName,
                        style: GoogleFonts.battambang(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      onPressed: () => context.push(AppRoutes.settings),
                      icon: Icon(Icons.settings_outlined,
                          color: cs.onSurfaceVariant),
                      tooltip: AppStrings.settings,
                    ),
                    const SizedBox(width: 4),
                  ],
                ),

                if (txnProvider.isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  SliverToBoxAdapter(
                    child: _buildContent(context, cs, seed, txnProvider),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme cs, Color seed,
      TransactionProvider txnProvider) {
    final now        = DateTime.now();
    final monthTxns  = txnProvider.transactions
        .where((t) => t.date.month == now.month && t.date.year == now.year)
        .toList();
    final totalIncome = monthTxns
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (s, t) => s + t.amount);
    final totalExpense = monthTxns
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (s, t) => s + t.amount);
    final balance    = totalIncome - totalExpense;
    final recentTxns = txnProvider.transactions.take(5).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Balance card ─────────────────────────────────────────────
          FadeSlideIn(
            child: _BalanceHeroCard(
              seed: seed,
              balance: balance,
              income: totalIncome,
              expense: totalExpense,
              month: DateFormat('MMMM yyyy').format(now),
            ),
          ),
          const SizedBox(height: 20),

          // ── Quick actions ─────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: _buildQuickActions(context, cs),
          ),
          const SizedBox(height: 24),

          // ── Recent transactions ───────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: _buildSectionHeader(
              context, cs,
              title: AppStrings.recentTransactions,
              onViewAll: txnProvider.transactions.length > 5
                  ? () => context.push(AppRoutes.transactions)
                  : null,
            ),
          ),
          const SizedBox(height: 10),

          if (recentTxns.isEmpty)
            FadeSlideIn(
              delay: const Duration(milliseconds: 160),
              child: AppEmptyState(
                message: AppStrings.noTransactions,
                emoji: '📭',
                actionLabel: AppStrings.addTransaction,
                onAction: () => context.push(AppRoutes.addTransaction),
              ),
            )
          else
            _buildRecentList(context, cs, recentTxns),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, ColorScheme cs) {
    return Row(
      children: [
        _QuickAction(
          label: AppStrings.expense,
          icon: Icons.arrow_downward_outlined,
          color: AppColors.expense,
          cs: cs,
          onTap: () => context.push(AppRoutes.addTransaction),
        ),
        const SizedBox(width: 10),
        _QuickAction(
          label: AppStrings.income,
          icon: Icons.arrow_upward_outlined,
          color: AppColors.income,
          cs: cs,
          onTap: () => context.push(AppRoutes.addTransaction),
        ),
        const SizedBox(width: 10),
        _QuickAction(
          label: AppStrings.debt,
          icon: Icons.handshake_outlined,
          color: cs.tertiary,
          cs: cs,
          onTap: () => context.push(AppRoutes.addDebt),
        ),
        const SizedBox(width: 10),
        _QuickAction(
          label: AppStrings.bills,
          icon: Icons.receipt_outlined,
          color: cs.secondary,
          cs: cs,
          onTap: () => context.push(AppRoutes.bills),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, ColorScheme cs,
      {required String title, VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.battambang(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              AppStrings.viewAll,
              style: GoogleFonts.battambang(
                fontSize: 13,
                color: cs.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentList(BuildContext context, ColorScheme cs,
      List<TransactionModel> txns) {
    return Consumer<CategoryProvider>(
      builder: (context, catProvider, _) {
        return Column(
          children: List.generate(txns.length, (i) {
            final txn = txns[i];
            final cat = catProvider.getById(txn.categoryId);
            final isIncome = txn.type == TransactionType.income;
            final color = isIncome ? AppColors.income : AppColors.expense;
            final sign  = isIncome ? '+' : '-';

            return FadeSlideIn(
              delay: Duration(milliseconds: 160 + i * 50),
              child: GestureDetector(
                onTap: () => showTransactionDetailSheet(
                  context,
                  transaction: txn,
                  category: cat,
                  onDelete: () async {
                    final auth = context.read<AuthProvider>();
                    if (auth.userId == null) return;
                    await context
                        .read<TransactionProvider>()
                        .delete(auth.userId!, txn.id);
                  },
                ),
                child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Center(
                        child: Text(
                          cat?.icon ?? (isIncome ? '💰' : '💸'),
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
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
                          if (txn.note != null && txn.note!.isNotEmpty)
                            Text(
                              txn.note!,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$sign\$${txn.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        Text(
                          DateFormat('dd MMM').format(txn.date),
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ),  // GestureDetector
            );
          }),
        );
      },
    );
  }
}

// ── Balance hero card ─────────────────────────────────────────────────────────

class _BalanceHeroCard extends StatelessWidget {
  final Color  seed;
  final double balance;
  final double income;
  final double expense;
  final String month;

  const _BalanceHeroCard({
    required this.seed,
    required this.balance,
    required this.income,
    required this.expense,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [seed, Color.lerp(seed, Colors.black, 0.28)!],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: seed.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month label
          Text(
            month,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.totalBalance,
            style: GoogleFonts.battambang(
              fontSize: 13,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),

          // Balance amount
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: balance),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOut,
            builder: (_, val, __) => Text(
              '\$ ${val.toStringAsFixed(2)}',
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ),

          const SizedBox(height: 20),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.15)),
          const SizedBox(height: 16),

          // Income / Expense row
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.arrow_upward_outlined,
                  label: AppStrings.totalIncome,
                  amount: income,
                  color: const Color(0xFF69F0AE),
                ),
              ),
              Container(
                  width: 1,
                  height: 36,
                  color: Colors.white.withValues(alpha: 0.2)),
              Expanded(
                child: _StatItem(
                  icon: Icons.arrow_downward_outlined,
                  label: AppStrings.totalExpense,
                  amount: expense,
                  color: const Color(0xFFFF5252),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final double   amount;
  final Color    color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.battambang(
                fontSize: 10,
                color: Colors.white60,
              ),
            ),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Quick action ──────────────────────────────────────────────────────────────

class _QuickAction extends StatelessWidget {
  final String    label;
  final IconData  icon;
  final Color     color;
  final ColorScheme cs;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.cs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.battambang(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
