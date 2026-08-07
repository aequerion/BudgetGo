import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class SpendingChart extends StatelessWidget {
  final List<double> dailySpending;
  final double dailyBudget;
  final int month;
  final int year;

  const SpendingChart({
    super.key,
    required this.dailySpending,
    required this.dailyBudget,
    required this.month,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    final maxSpending = dailySpending.isEmpty 
        ? dailyBudget 
        : dailySpending.reduce((a, b) => a > b ? a : b);
    final maxY = (maxSpending > dailyBudget ? maxSpending : dailyBudget) * 1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem('Spending', const Color(0xFF6C5CE7)),
            const SizedBox(width: 24),
            _buildLegendItem('Budget', const Color(0xFFFF6B6B)),
          ],
        ),
        const SizedBox(height: 16),
        
        // Chart
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              minY: 0,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (group) => const Color(0xFF2D2D44),
                  tooltipRoundedRadius: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final day = group.x + 1;
                    final spending = dailySpending[group.x];
                    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
                    return BarTooltipItem(
                      'Day $day\n${currencyFormat.format(spending)}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final day = value.toInt() + 1;
                      // Show every 5th day
                      if (day == 1 || day % 5 == 0 || day == dailySpending.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '$day',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 10,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    reservedSize: 28,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          '₹${value.toInt()}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 10,
                          ),
                        ),
                      );
                    },
                    reservedSize: 45,
                    interval: maxY / 4,
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.white.withOpacity(0.1),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              barGroups: _buildBarGroups(),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: dailyBudget,
                    color: const Color(0xFFFF6B6B).withOpacity(0.7),
                    strokeWidth: 2,
                    dashArray: [5, 5],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      style: const TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      labelResolver: (line) => 'Budget',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<BarChartGroupData> _buildBarGroups() {
    return List.generate(dailySpending.length, (index) {
      final spending = dailySpending[index];
      final isOverBudget = spending > dailyBudget;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: spending,
            color: isOverBudget 
                ? const Color(0xFFFF6B6B) 
                : const Color(0xFF6C5CE7),
            width: dailySpending.length > 20 ? 6 : 10,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class MiniSpendingChart extends StatelessWidget {
  final List<double> dailySpending;
  final double dailyBudget;

  const MiniSpendingChart({
    super.key,
    required this.dailySpending,
    required this.dailyBudget,
  });

  @override
  Widget build(BuildContext context) {
    final maxSpending = dailySpending.isEmpty 
        ? dailyBudget 
        : dailySpending.reduce((a, b) => a > b ? a : b);
    final maxY = (maxSpending > dailyBudget ? maxSpending : dailyBudget) * 1.2;

    return SizedBox(
      height: 60,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          minY: 0,
          barTouchData: BarTouchData(enabled: false),
          titlesData: const FlTitlesData(show: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(dailySpending.length, (index) {
            final spending = dailySpending[index];
            final isOverBudget = spending > dailyBudget;
            
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: spending,
                  color: isOverBudget 
                      ? const Color(0xFFFF6B6B) 
                      : const Color(0xFF6C5CE7),
                  width: 4,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(2),
                    topRight: Radius.circular(2),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}