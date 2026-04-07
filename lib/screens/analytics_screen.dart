import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/expense_pie_chart.dart';
import '../widgets/section_header.dart';

/// Analytics screen showing monthly summary and category breakdown charts.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── Monthly Summary ───────────────────────────────────────
              _MonthlySummaryCard(
                income: provider.monthlyIncome,
                expense: provider.monthlyExpense,
              ),
              const SizedBox(height: 20),

              // ── Expense Pie Chart ─────────────────────────────────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Expenses by Category'),
                      const SizedBox(height: 20),
                      ExpensePieChart(
                        data: provider.monthlyExpenseByCategory,
                        compact: false,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Bar chart – income vs expense last 6 months ───────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                          title: 'Income vs Expense (6 months)'),
                      const SizedBox(height: 20),
                      _MonthlyBarChart(transactions: provider.transactions),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Category breakdown table ──────────────────────────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Category Details'),
                      const SizedBox(height: 16),
                      _CategoryTable(
                          data: provider.monthlyExpenseByCategory),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }
}

// ─── Monthly Summary Card ──────────────────────────────────────────────────────

class _MonthlySummaryCard extends StatelessWidget {
  final double income;
  final double expense;

  const _MonthlySummaryCard(
      {required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final savings = income - expense;
    final savingsRate =
        income > 0 ? ((savings / income) * 100).clamp(0, 100) : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This Month',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatTile(
                  label: 'Income',
                  value: fmt.format(income),
                  color: AppTheme.income,
                  icon: Icons.arrow_downward_rounded,
                ),
                const SizedBox(width: 12),
                _StatTile(
                  label: 'Expense',
                  value: fmt.format(expense),
                  color: AppTheme.expense,
                  icon: Icons.arrow_upward_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Savings progress bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Savings Rate',
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary),
                ),
                Text(
                  '${savingsRate.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.income,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: savingsRate / 100,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor:
                    const AlwaysStoppedAnimation(AppTheme.income),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatTile(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bar Chart: income vs expense per month ────────────────────────────────────

class _MonthlyBarChart extends StatelessWidget {
  final List transactions;

  const _MonthlyBarChart({required this.transactions});

  @override
  Widget build(BuildContext context) {
    // Build last 6 months data
    final now = DateTime.now();
    final months = List.generate(6, (i) {
      final m = DateTime(now.year, now.month - (5 - i));
      return m;
    });

    final barGroups = <BarChartGroupData>[];
    double maxY = 100;

    for (int i = 0; i < months.length; i++) {
      final m = months[i];
      final monthly = transactions.where(
          (t) => t.date.year == m.year && t.date.month == m.month);
      final income =
          monthly.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
      final expense =
          monthly.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
      if (income > maxY) maxY = income;
      if (expense > maxY) maxY = expense;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: income,
              color: AppTheme.income,
              width: 10,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4)),
            ),
            BarChartRodData(
              toY: expense,
              color: AppTheme.expense,
              width: 10,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: maxY * 1.2,
              barGroups: barGroups,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => const FlLine(
                  color: AppTheme.divider,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (val, _) {
                      final m = months[val.toInt()];
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          DateFormat('MMM').format(m),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legendDot(AppTheme.income, 'Income'),
            const SizedBox(width: 20),
            _legendDot(AppTheme.expense, 'Expense'),
          ],
        ),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }
}

// ─── Category Table ────────────────────────────────────────────────────────────

class _CategoryTable extends StatelessWidget {
  final Map<String, double> data;

  const _CategoryTable({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Text(
        'No expense data for this month.',
        style: TextStyle(color: AppTheme.textSecondary),
      );
    }

    final fmt = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final total = data.values.fold(0.0, (s, v) => s + v);
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sorted.map((e) {
        final pct = total > 0 ? e.value / total : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    '${e.key}  ${TransactionCategory.iconFor(e.key)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    fmt.format(e.value),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${(pct * 100).toStringAsFixed(0)}%',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor:
                      const AlwaysStoppedAnimation(AppTheme.primary),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

