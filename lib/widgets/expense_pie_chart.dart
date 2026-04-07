import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

/// Pie chart that visualises expense breakdown by category.
class ExpensePieChart extends StatefulWidget {
  final Map<String, double> data; // {category: amount}
  final bool compact; // smaller version for dashboard

  const ExpensePieChart({
    super.key,
    required this.data,
    this.compact = false,
  });

  @override
  State<ExpensePieChart> createState() => _ExpensePieChartState();
}

class _ExpensePieChartState extends State<ExpensePieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const Center(
        child: Text(
          'No expense data yet',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }

    final entries = widget.data.entries.toList();
    final total = entries.fold(0.0, (sum, e) => sum + e.value);

    return widget.compact
        ? _buildCompact(entries, total)
        : _buildFull(entries, total);
  }

  Widget _buildCompact(
      List<MapEntry<String, double>> entries, double total) {
    return SizedBox(
      height: 160,
      child: Row(
        children: [
          Expanded(child: _buildPieChart(entries, total, compact: true)),
          const SizedBox(width: 8),
          _buildLegend(entries, total, compact: true),
        ],
      ),
    );
  }

  Widget _buildFull(
      List<MapEntry<String, double>> entries, double total) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: _buildPieChart(entries, total, compact: false),
        ),
        const SizedBox(height: 24),
        _buildLegend(entries, total, compact: false),
      ],
    );
  }

  Widget _buildPieChart(
      List<MapEntry<String, double>> entries, double total,
      {required bool compact}) {
    return PieChart(
      PieChartData(
        pieTouchData: PieTouchData(
          touchCallback: (event, response) {
            if (!event.isInterestedForInteractions ||
                response == null ||
                response.touchedSection == null) {
              setState(() => _touchedIndex = -1);
              return;
            }
            setState(() {
              _touchedIndex =
                  response.touchedSection!.touchedSectionIndex;
            });
          },
        ),
        borderData: FlBorderData(show: false),
        sectionsSpace: 2,
        centerSpaceRadius: compact ? 30 : 50,
        sections: List.generate(entries.length, (i) {
          final isTouched = i == _touchedIndex;
          final pct = entries[i].value / total * 100;
          return PieChartSectionData(
            color: AppTheme.categoryColors[i % AppTheme.categoryColors.length],
            value: entries[i].value,
            title: isTouched
                ? '${pct.toStringAsFixed(1)}%'
                : compact
                    ? ''
                    : '${pct.toStringAsFixed(0)}%',
            radius: isTouched
                ? (compact ? 50 : 70)
                : (compact ? 42 : 60),
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLegend(
      List<MapEntry<String, double>> entries, double total,
      {required bool compact}) {
    final fmt = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    return Wrap(
      spacing: compact ? 8 : 12,
      runSpacing: compact ? 6 : 10,
      children: List.generate(entries.length, (i) {
        final color =
            AppTheme.categoryColors[i % AppTheme.categoryColors.length];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              compact
                  ? entries[i].key
                  : '${entries[i].key}  ${fmt.format(entries[i].value)}',
              style: TextStyle(
                fontSize: compact ? 11 : 13,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      }),
    );
  }
}
