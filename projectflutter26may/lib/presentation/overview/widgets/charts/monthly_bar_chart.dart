import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants.dart';
import '../../../../data/models/analytics_data.dart';

class MonthlyBarChart extends StatelessWidget {
  final List<DailyMetric> data;

  const MonthlyBarChart({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('Insufficient monthly data.'));
    }

    final currencyFormat = NumberFormat.compact();

    double maxVal = data.fold(0.0, (prev, element) => element.value > prev ? element.value : prev);
    maxVal = maxVal * 1.15; // padding

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxVal,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.backgroundSurface.withOpacity(0.95),
            tooltipBorder: const BorderSide(color: AppColors.neonCyan, width: 1),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final date = data[group.x.toInt()].date;
              return BarTooltipItem(
                '${DateFormat('MMM yyyy').format(date)}\n',
                const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                children: [
                  TextSpan(
                    text: '\$${NumberFormat.decimalPattern().format(rod.toY.toInt())}',
                    style: const TextStyle(
                      color: AppColors.neonCyan,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                int idx = value.toInt();
                if (idx >= 0 && idx < data.length) {
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      DateFormat('MMM').format(data[idx].date),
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
              reservedSize: 22,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: maxVal / 3,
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
              reservedSize: 32,
            ),
          ),
        ),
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
        borderData: FlBorderData(show: false),
        barGroups: List.generate(data.length, (index) {
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data[index].value,
                gradient: const LinearGradient(
                  colors: [AppColors.electricBlue, AppColors.neonCyan],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                width: 14,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxVal * 0.9,
                  color: AppColors.backgroundSurface.withOpacity(0.4),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
