import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_item.dart';
import 'add_edit_transaction_screen.dart';

/// Lists all transactions with filter options (date range, category, type).
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  // Active filters
  DateTime? _from;
  DateTime? _to;
  String _selectedCategory = '';
  String _selectedType = '';

  List<Transaction> _filtered = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Initial load — show all transactions from the provider snapshot.
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyFilters());
  }

  Future<void> _applyFilters() async {
    setState(() => _loading = true);
    final provider = context.read<TransactionProvider>();
    final result = await provider.loadFiltered(
      from: _from,
      to: _to,
      category: _selectedCategory,
      type: _selectedType,
    );
    setState(() {
      _filtered = result;
      _loading = false;
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      initialDateRange: _from != null && _to != null
          ? DateTimeRange(start: _from!, end: _to!)
          : null,
      builder: (context, child) => Theme(
        data: ThemeData(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _from = range.start;
        _to = range.end;
      });
      _applyFilters();
    }
  }

  void _clearFilters() {
    setState(() {
      _from = null;
      _to = null;
      _selectedCategory = '';
      _selectedType = '';
    });
    _applyFilters();
  }

  bool get _hasFilters =>
      _from != null ||
      _to != null ||
      _selectedCategory.isNotEmpty ||
      _selectedType.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          if (_hasFilters)
            TextButton(
              onPressed: _clearFilters,
              child: const Text(
                'Clear',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter bar ──────────────────────────────────────────────
          _FilterBar(
            from: _from,
            to: _to,
            selectedCategory: _selectedCategory,
            selectedType: _selectedType,
            onDateTap: _pickDateRange,
            onCategoryChanged: (val) {
              setState(() => _selectedCategory = val ?? '');
              _applyFilters();
            },
            onTypeChanged: (val) {
              setState(() => _selectedType = val ?? '');
              _applyFilters();
            },
          ),

          // ── List ─────────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No transactions found.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : Consumer<TransactionProvider>(
                        builder: (context, provider, _) {
                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                            itemCount: _filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final t = _filtered[i];
                              return TransactionItem(
                                transaction: t,
                                onTap: () => _openEdit(context, t, provider),
                                onDelete: () async {
                                  await provider.deleteTransaction(t.id!);
                                  _applyFilters();
                                },
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const AddEditTransactionScreen()),
          );
          _applyFilters();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openEdit(BuildContext context, Transaction t,
      TransactionProvider provider) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AddEditTransactionScreen(transaction: t)),
    );
    _applyFilters();
  }
}

// ─── Filter Bar ────────────────────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  final DateTime? from;
  final DateTime? to;
  final String selectedCategory;
  final String selectedType;
  final VoidCallback onDateTap;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onTypeChanged;

  const _FilterBar({
    required this.from,
    required this.to,
    required this.selectedCategory,
    required this.selectedType,
    required this.onDateTap,
    required this.onCategoryChanged,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('MMM d');
    final dateLabel = from != null && to != null
        ? '${dateFmt.format(from!)} – ${dateFmt.format(to!)}'
        : 'Date Range';

    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Date range chip
            _FilterChip(
              label: dateLabel,
              icon: Icons.calendar_today_outlined,
              active: from != null,
              onTap: onDateTap,
            ),
            const SizedBox(width: 8),

            // Category dropdown
            _DropdownChip(
              hint: 'Category',
              value: selectedCategory.isEmpty ? null : selectedCategory,
              items: ['', ...TransactionCategory.all],
              itemLabel: (c) => c.isEmpty ? 'All Categories' : c,
              onChanged: onCategoryChanged,
            ),
            const SizedBox(width: 8),

            // Type dropdown
            _DropdownChip(
              hint: 'Type',
              value: selectedType.isEmpty ? null : selectedType,
              items: const ['', 'income', 'expense'],
              itemLabel: (t) {
                if (t.isEmpty) return 'All Types';
                return t[0].toUpperCase() + t.substring(1);
              },
              onChanged: onTypeChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppTheme.primary.withOpacity(0.1)
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: active
              ? Border.all(color: AppTheme.primary, width: 1)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: active ? AppTheme.primary : AppTheme.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: active ? AppTheme.primary : AppTheme.textSecondary,
                fontWeight:
                    active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownChip extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final String Function(String) itemLabel;
  final ValueChanged<String?> onChanged;

  const _DropdownChip({
    required this.hint,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final active = value != null && value!.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: active
            ? AppTheme.primary.withOpacity(0.1)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: active ? Border.all(color: AppTheme.primary, width: 1) : null,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value ?? '',
          hint: Text(hint,
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary)),
          isDense: true,
          borderRadius: BorderRadius.circular(12),
          style: TextStyle(
            fontSize: 13,
            color: active ? AppTheme.primary : AppTheme.textSecondary,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
          ),
          items: items
              .map((i) => DropdownMenuItem(
                    value: i,
                    child: Text(itemLabel(i)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
