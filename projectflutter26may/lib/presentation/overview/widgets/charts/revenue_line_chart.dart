import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants.dart';
import '../../../../data/models/analytics_data.dart';

class RevenueLineChart extends StatelessWidget {
  final List<DailyMetric> data;

  const RevenueLineChart({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('Insufficient timeline metrics.'));
    }

    final currencyFormat = NumberFormat.compactSimpleCurrency(locale: 'en_US');

    // Prepare chart coordinates
    final List<FlSpot> spots = [];
    double minX = 0;
    double maxX = (data.length - 1).toDouble();
    double minY = double.infinity;
    double maxY = -double.infinity;

    for (int i = 0; i < data.length; i++) {
      double val = data[i].value;
      spots.add(FlSpot(i.toDouble(), val));
      if (val < minY) minY = val;
      if (val > maxY) maxY = val;
    }

    // Pad Y axis slightly
    minY = minY * 0.9;
    maxY = maxY * 1.1;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.blueGrey.withOpacity(0.08),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: 6, // Show labels every 6 days to avoid overlap
              getTitlesWidget: (value, meta) {
                int idx = value.toInt();
                if (idx >= 0 && idx < data.length) {
                  final date = data[idx].date;
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      DateFormat('MMM dd').format(date),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.bold,
                        fontSize: 9,
                      ),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (maxY - minY) / 4,
              getTitlesWidget: (value, meta) {
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    currencyFormat.format(value),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.bold,
                      fontSize: 8,
                    ),
                  ),
                );
              },
              reservedSize: 38,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.backgroundSurface.withOpacity(0.95),
            tooltipBorder: const BorderSide(color: AppColors.neonCyan, width: 1),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((touchedSpot) {
                final date = data[touchedSpot.x.toInt()].date;
                return LineTooltipItem(
                  '${DateFormat('MMM dd, yyyy').format(date)}\n',
                  const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text: '\$${touchedSpot.y.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.neonCyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: const LinearGradient(
              colors: [AppColors.electricBlue, AppColors.neonCyan],
            ),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppColors.neonCyan.withOpacity(0.2),
                  AppColors.electricBlue.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
