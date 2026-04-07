import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_card.dart';
import '../widgets/expense_pie_chart.dart';
import '../widgets/section_header.dart';
import '../widgets/transaction_item.dart';
import 'add_edit_transaction_screen.dart';

/// Dashboard — shows balance overview, recent transactions, and a chart preview.
class HomeScreen extends StatelessWidget {
  /// Callback to switch to the Transactions tab from the parent navigator.
  final VoidCallback onViewAllTransactions;

  const HomeScreen({super.key, required this.onViewAllTransactions});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Consumer<TransactionProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return RefreshIndicator(
              onRefresh: provider.loadTransactions,
              child: CustomScrollView(
                slivers: [
                  // ── App bar area ─────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      color: AppTheme.primary,
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Hello 👋',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Text(
                                    'My Finance',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              CircleAvatar(
                                backgroundColor: Colors.white24,
                                child: const Icon(Icons.person,
                                    color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Balance card (overlaps blue header) ──────────────
                  SliverToBoxAdapter(
                    child: Transform.translate(
                      offset: const Offset(0, -20),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: BalanceCard(
                          balance: provider.totalBalance,
                          income: provider.monthlyIncome,
                          expense: provider.monthlyExpense,
                        ),
                      ),
                    ),
                  ),

                  // ── Expense chart preview ────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionHeader(
                                  title: 'Spending Overview'),
                              const SizedBox(height: 16),
                              ExpensePieChart(
                                data: provider.monthlyExpenseByCategory,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── Recent transactions header ────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: SectionHeader(
                        title: 'Recent Transactions',
                        actionLabel: 'See all',
                        onAction: onViewAllTransactions,
                      ),
                    ),
                  ),

                  // ── Recent transaction list ───────────────────────────
                  if (provider.recentTransactions.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'No transactions yet.\nTap + to add one!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final t = provider.recentTransactions[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: TransactionItem(
                                transaction: t,
                                onTap: () => _openEdit(context, t),
                                onDelete: () =>
                                    provider.deleteTransaction(t.id!),
                              ),
                            );
                          },
                          childCount: provider.recentTransactions.length,
                        ),
                      ),
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _openAdd(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => const AddEditTransactionScreen()),
    );
  }

  void _openEdit(BuildContext context, transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
              AddEditTransactionScreen(transaction: transaction)),
    );
  }
}
