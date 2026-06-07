import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants.dart';
import '../../../../data/models/analytics_data.dart';

class CategoryDonutChart extends StatefulWidget {
  final List<CategoryMetric> metrics;

  const CategoryDonutChart({Key? key, required this.metrics}) : super(key: key);

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  int touchedIndex = -1;

  final List<Color> colors = [
    AppColors.neonCyan,
    AppColors.electricBlue,
    AppColors.neonPink,
    AppColors.cyberPurple,
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.metrics.isEmpty) {
      return const Center(child: Text('No segment data available.'));
    }

    return Column(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 4,
              centerSpaceRadius: 40,
              sections: _buildPieSections(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Custom Legend labels
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: List.generate(widget.metrics.length, (index) {
            final metric = widget.metrics[index];
            final color = colors[index % colors.length];
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 4,
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${metric.category} (${metric.percentage}%)',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 8.5,
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    return List.generate(widget.metrics.length, (i) {
      final isTouched = i == touchedIndex;
      final fontSize = isTouched ? 14.0 : 10.0;
      final radius = isTouched ? 30.0 : 22.0;
      final metric = widget.metrics[i];
      final color = colors[i % colors.length];

      return PieChartSectionData(
        color: color,
        value: metric.percentage,
        title: '${metric.percentage.toInt()}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.black,
          shadows: const [
            Shadow(
              blurRadius: 2.0,
              color: Colors.white,
              offset: Offset(0, 0),
            ),
          ],
        ),
      );
    });
  }
}
