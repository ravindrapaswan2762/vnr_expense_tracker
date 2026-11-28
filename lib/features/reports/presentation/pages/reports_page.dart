import 'package:flutter/material.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F3FB);
    const primary = Color(0xFF6C4CE7);

    // Dummy report data
    final weeklySpending = [
      {'day': 'Mon', 'amount': 1200.0, 'height': 0.45},
      {'day': 'Tue', 'amount': 850.0, 'height': 0.32},
      {'day': 'Wed', 'amount': 2400.0, 'height': 0.85},
      {'day': 'Thu', 'amount': 1500.0, 'height': 0.55},
      {'day': 'Fri', 'amount': 2800.0, 'height': 1.0},
      {'day': 'Sat', 'amount': 1900.0, 'height': 0.68},
      {'day': 'Sun', 'amount': 950.0, 'height': 0.35},
    ];

    final categoryBreakdown = [
      {'name': 'Work', 'amount': 18500.0, 'pct': '42%', 'color': AppTheme.workColor, 'icon': Icons.laptop_mac_rounded},
      {'name': 'Food & Dining', 'amount': 8950.0, 'pct': '21%', 'color': AppTheme.foodColor, 'icon': Icons.restaurant_rounded},
      {'name': 'Travel', 'amount': 9200.0, 'pct': '22%', 'color': AppTheme.travelColor, 'icon': Icons.flight_takeoff_rounded},
      {'name': 'Personal', 'amount': 6500.0, 'pct': '15%', 'color': AppTheme.personalColor, 'icon': Icons.person_rounded},
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFFE8E0FF),
                    child: const Text('👦', style: TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Analytics & Insights',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6C6C80),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Spending Reports',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bell
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.notifications_outlined,
                            color: Color(0xFF1A1A2E), size: 20),
                      ),
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '2',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Top Summary Cards Row ──────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.arrow_downward_rounded,
                                  color: Color(0xFF34C759), size: 16),
                              SizedBox(width: 4),
                              Text('This Month',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF8E8EA0))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '₹43,150',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '-8.4% vs last month',
                            style: TextStyle(fontSize: 10, color: Color(0xFF34C759), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.calendar_today_rounded,
                                  color: primary, size: 14),
                              SizedBox(width: 4),
                              Text('Daily Avg',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF8E8EA0))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '₹1,438',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Optimal pace',
                            style: TextStyle(fontSize: 10, color: Color(0xFF6C4CE7), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Weekly Spending Bar Chart ──────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Weekly Activity',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        Text(
                          'Last 7 Days',
                          style: TextStyle(fontSize: 11, color: Color(0xFF8E8EA0)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Bar Chart
                    SizedBox(
                      height: 130,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: weeklySpending.map((item) {
                          final heightFactor = item['height'] as double;
                          final day = item['day'] as String;
                          final amount = item['amount'] as double;
                          final isHighest = heightFactor >= 0.9;

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${(amount / 1000).toStringAsFixed(1)}k',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF8E8EA0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 22,
                                height: 80 * heightFactor,
                                decoration: BoxDecoration(
                                  color: isHighest
                                      ? primary
                                      : primary.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                day,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isHighest
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isHighest
                                      ? primary
                                      : const Color(0xFF8E8EA0),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Category Breakdown List ────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Category Breakdown',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...categoryBreakdown.map((cat) {
                      final color = cat['color'] as Color;
                      final name = cat['name'] as String;
                      final amount = cat['amount'] as double;
                      final pct = cat['pct'] as String;
                      final icon = cat['icon'] as IconData;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, color: color, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pct,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF8E8EA0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(amount),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
