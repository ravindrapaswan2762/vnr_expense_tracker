import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../tasks/domain/entities/task.dart';

class SpendingChart extends StatefulWidget {
  final Map<TaskCategory, double> spendingByCategory;
  final double totalSpent;

  const SpendingChart({
    super.key,
    required this.spendingByCategory,
    required this.totalSpent,
  });

  @override
  State<SpendingChart> createState() => _SpendingChartState();
}

class _SpendingChartState extends State<SpendingChart> {
  int _touchedIndex = -1;

  // Fixed category order matching the design: Food, Travel, Personal, Work
  static const _orderedCategories = [
    TaskCategory.food,
    TaskCategory.travel,
    TaskCategory.personal,
    TaskCategory.work,
  ];

  @override
  Widget build(BuildContext context) {
    final entries = _orderedCategories
        .where((cat) =>
            (widget.spendingByCategory[cat] ?? 0) > 0)
        .map((cat) => MapEntry(cat, widget.spendingByCategory[cat]!))
        .toList();

    if (entries.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(child: Text('No spending data yet')),
      );
    }

    final totalSpent = widget.totalSpent;

    final sections = List.generate(entries.length, (i) {
      final touched = i == _touchedIndex;
      final color = AppTheme.categoryColor(entries[i].key);
      return PieChartSectionData(
        color: color,
        value: entries[i].value,
        title: '',
        radius: touched ? 20 : 16,
      );
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──
          Row(
            children: [
              const Icon(Icons.bar_chart_rounded,
                  size: 20, color: Color(0xFF6C4CE7)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Spending Overview',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3FB),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'This Month',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A5A7A),
                      ),
                    ),
                    SizedBox(width: 3),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        size: 14, color: Color(0xFF5A5A7A)),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Chart + Legend ──
          LayoutBuilder(
            builder: (context, constraints) {
              const chartSize = 92.0;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Compact Donut chart
                  SizedBox(
                    width: chartSize,
                    height: chartSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sections: sections,
                            pieTouchData: PieTouchData(
                              touchCallback: (event, response) {
                                setState(() {
                                  if (!event.isInterestedForInteractions ||
                                      response == null ||
                                      response.touchedSection == null) {
                                    _touchedIndex = -1;
                                  } else {
                                    _touchedIndex = response
                                        .touchedSection!.touchedSectionIndex;
                                  }
                                });
                              },
                            ),
                            centerSpaceRadius: 26,
                            sectionsSpace: 2,
                          ),
                        ),
                        // Center label
                        Padding(
                          padding: const EdgeInsets.all(4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  CurrencyFormatter.format(totalSpent),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ),
                              const Text(
                                'Spent',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF8E8EA0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Legend
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(entries.length, (i) {
                        final entry = entries[i];
                        final color = AppTheme.categoryColor(entry.key);
                        final pct = totalSpent > 0
                            ? (entry.value / totalSpent * 100)
                                .toStringAsFixed(0)
                            : '0';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  entry.key.displayName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF5A5A7A),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                CurrencyFormatter.format(entry.value),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '$pct%',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF8E8EA0),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
