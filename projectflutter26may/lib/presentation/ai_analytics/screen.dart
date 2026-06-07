import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../state/dashboard_provider.dart';
import '../../data/models/analytics_data.dart';
import '../shared/glass_card.dart';

class AIAnalyticsScreen extends ConsumerWidget {
  const AIAnalyticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final dataset = state.dataset;

    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.neonCyan),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final isTablet = constraints.maxWidth >= 768 && constraints.maxWidth < 1024;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderTitle(context),
              const SizedBox(height: 24),

              // 1. Interactive Scatterplot & Predictor Grid
              _buildTopSection(dataset, isDesktop, isTablet),
              const SizedBox(height: 24),

              // 2. Trend Heatmap & Insights Cards
              _buildMiddleSection(dataset, isDesktop, isTablet),
              const SizedBox(height: 24),

              // 3. Anomaly Detection Table
              _buildAnomalySection(dataset),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderTitle(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NEURAL ANALYTICS CENTER',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Deep anomaly matrices, predictive trends, and user segment clustering.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ],
    );
  }

  Widget _buildTopSection(dynamic dataset, bool isDesktop, bool isTablet) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Scatterplot (60% width)
          Expanded(
            flex: 3,
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('CUSTOMER COHORT SCATTERPLOT', 'Clustering users by Conversion Rate & Avg Ticket Value'),
                  const SizedBox(height: 24),
                  Container(height: 280, child: _buildScatterChart(dataset.scatterPoints)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          // AI Predictor widget (40% width)
          Expanded(
            flex: 2,
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('PREDICTIVE FORECASTING', 'Auto-generated neural simulations'),
                  const SizedBox(height: 24),
                  _buildPredictiveWidget(dataset),
                ],
              ),
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('CUSTOMER COHORT SCATTERPLOT', 'Clustering users by Conversion Rate & Avg Ticket Value'),
                const SizedBox(height: 24),
                Container(height: 240, child: _buildScatterChart(dataset.scatterPoints)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('PREDICTIVE FORECASTING', 'Auto-generated neural simulations'),
                const SizedBox(height: 24),
                _buildPredictiveWidget(dataset),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildMiddleSection(dynamic dataset, bool isDesktop, bool isTablet) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heatmap matrix (50% width)
          Expanded(
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('OPERATIONAL DENSITY HEATMAP', 'System activity levels by Day and Hour'),
                  const SizedBox(height: 24),
                  _buildHeatmapMatrix(),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          // AI Recommendations Insights (50% width)
          Expanded(
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('NEURAL INSIGHT RECOMMENDATIONS', 'Realtime AI-powered diagnostic markers'),
                  const SizedBox(height: 20),
                  _buildInsightsList(dataset.insights),
                ],
              ),
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('OPERATIONAL DENSITY HEATMAP', 'System activity levels by Day and Hour'),
                const SizedBox(height: 24),
                _buildHeatmapMatrix(),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('NEURAL INSIGHT RECOMMENDATIONS', 'Realtime AI-powered diagnostic markers'),
                const SizedBox(height: 20),
                _buildInsightsList(dataset.insights),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildScatterChart(List<ScatterPointData> points) {
    return ScatterChart(
      ScatterChartData(
        scatterSpots: List.generate(points.length, (index) {
          final p = points[index];
          return ScatterSpot(
            p.x,
            p.y,
            dotPainter: FlDotCirclePainter(
              radius: 8.0,
              color: index % 3 == 0
                  ? AppColors.neonPink
                  : (index % 3 == 1 ? AppColors.neonCyan : AppColors.electricBlue),
            ),
          );
        }),
        minX: 0,
        maxX: 6.0,
        minY: 0,
        maxY: 600.0,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) => FlLine(color: Colors.blueGrey.withOpacity(0.06), strokeWidth: 1),
          getDrawingVerticalLine: (_) => FlLine(color: Colors.blueGrey.withOpacity(0.06), strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            axisNameWidget: const Text('Conversion Rate (%)', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1.0,
              getTitlesWidget: (val, meta) => Text('${val.toInt()}%', style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5)),
            ),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: const Text('Avg Order Value (\$)', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
            sideTitles: SideTitles(
              showTitles: true,
              interval: 150.0,
              getTitlesWidget: (val, meta) => Text('\$${val.toInt()}', style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5)),
            ),
          ),
        ),
        scatterTouchData: ScatterTouchData(
          handleBuiltInTouches: true,
          touchTooltipData: ScatterTouchTooltipData(
            getTooltipColor: (_) => AppColors.backgroundSurface.withOpacity(0.95),
            tooltipBorder: const BorderSide(color: AppColors.neonCyan),
            getTooltipItems: (touchedSpot) {
              final idx = points.indexWhere((p) => p.x == touchedSpot.x && p.y == touchedSpot.y);
              if (idx != -1) {
                final p = points[idx];
                return ScatterTooltipItem(
                  '${p.label}\n',
                  textStyle: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 11),
                  children: [
                    TextSpan(
                      text: 'CR: ${touchedSpot.x.toStringAsFixed(1)}% | AOV: \$${touchedSpot.y.toInt()}',
                      style: const TextStyle(color: AppColors.neonCyan, fontSize: 10),
                    )
                  ],
                );
              }
              return null;
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPredictiveWidget(dynamic dataset) {
    return Column(
      children: [
        _buildPredictiveMetricRow('PROJECTED NEXT-MONTH REVENUE', dataset.totalRevenue * 1.145, '+14.5%', true),
        const SizedBox(height: 16),
        _buildPredictiveMetricRow('FORECASTED BOUNCE FACTOR', 18.4, '-4.2%', false),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.cyberPurple.withOpacity(0.08),
            border: Border.all(color: AppColors.cyberPurple.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.neonPink, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'AI suggests allocating 8% more budget to SaaS subscriptions for maximum return next quarter.',
                  style: TextStyle(fontSize: 10.5, color: AppColors.textPrimary.withOpacity(0.9)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPredictiveMetricRow(String label, double value, String change, bool isPositive) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface.withOpacity(0.4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                label.contains('REVENUE') ? currencyFormat.format(value) : '${value.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 18, color: AppColors.textPrimary, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isPositive ? AppColors.successGreen.withOpacity(0.12) : AppColors.dangerRed.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              change,
              style: TextStyle(
                color: isPositive ? AppColors.successGreen : AppColors.dangerRed,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapMatrix() {
    // Generate a beautiful activity matrix grid (7 days x 12 intervals)
    final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final Random rand = Random(42); // seed to stay stable

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 7 * 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 12,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
          ),
          itemBuilder: (context, index) {
            int d = index ~/ 12;
            int h = index % 12;
            
            // Generate pseudo activity level
            double activity = rand.nextDouble();
            if (d == 5 || d == 6) activity *= 0.4; // weekend is calmer
            if (h > 4 && h < 9) activity *= 1.4; // peak business hours

            Color cellColor = AppColors.backgroundObsidian;
            if (activity > 0.8) {
              cellColor = AppColors.neonCyan;
            } else if (activity > 0.5) {
              cellColor = AppColors.electricBlue;
            } else if (activity > 0.2) {
              cellColor = AppColors.cyberPurple.withOpacity(0.6);
            } else if (activity > 0.05) {
              cellColor = AppColors.backgroundSurface;
            }

            return Container(
              decoration: BoxDecoration(
                color: cellColor,
                borderRadius: BorderRadius.circular(2),
                boxShadow: activity > 0.8
                    ? [BoxShadow(color: AppColors.neonCyan.withOpacity(0.3), blurRadius: 4)]
                    : null,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        // Heatmap Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text('Low Activity', style: TextStyle(fontSize: 8, color: AppColors.textMuted)),
            const SizedBox(width: 6),
            _buildHeatmapLegendBox(AppColors.backgroundSurface),
            _buildHeatmapLegendBox(AppColors.cyberPurple.withOpacity(0.6)),
            _buildHeatmapLegendBox(AppColors.electricBlue),
            _buildHeatmapLegendBox(AppColors.neonCyan),
            const SizedBox(width: 6),
            const Text('High Glow Peak', style: TextStyle(fontSize: 8, color: AppColors.textMuted)),
          ],
        ),
      ],
    );
  }

  Widget _buildHeatmapLegendBox(Color color) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(right: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1.5)),
    );
  }

  Widget _buildInsightsList(List<AIInsight> insights) {
    return Column(
      children: insights.map((insight) {
        Color highlightColor = AppColors.neonCyan;
        if (insight.type == 'risk') highlightColor = AppColors.neonPink;
        if (insight.type == 'success') highlightColor = AppColors.successGreen;
        if (insight.type == 'info') highlightColor = AppColors.warningOrange;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundSurface.withOpacity(0.4),
              borderRadius: BorderRadius.circular(10),
              border: Border(
                left: BorderSide(color: highlightColor, width: 3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: highlightColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    insight.type == 'risk'
                        ? Icons.warning_amber
                        : (insight.type == 'success' ? Icons.check_circle_outline : Icons.info_outline),
                    color: highlightColor,
                    size: 14,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        insight.text,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            insight.timeText,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 8),
                          ),
                          Text(
                            'Impact Rating: ${insight.impactScore.toStringAsFixed(1)}/10.0',
                            style: TextStyle(color: highlightColor, fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAnomalySection(dynamic dataset) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('NEURAL ANOMALY DETECTIONS', 'Historical record of extreme spikes or network disruptions'),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 42,
              dataRowHeight: 52,
              columns: const [
                DataColumn(label: Text('Anomaly Code', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Trigger Metric', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Deviation', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Threat Level', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold))),
                DataColumn(label: Text('System Diagnostic Summary', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold))),
              ],
              rows: (dataset.anomalies as List<AnomalyRecord>).map((a) {
                Color alertColor = AppColors.successGreen;
                if (a.riskIndicator == 'HIGH') alertColor = AppColors.dangerRed;
                if (a.riskIndicator == 'MEDIUM') alertColor = AppColors.warningOrange;

                return DataRow(
                  cells: [
                    DataCell(Text(a.id, style: const TextStyle(fontFamily: 'Share Tech Mono', color: AppColors.textPrimary))),
                    DataCell(Text(a.metricName, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
                    DataCell(Text(
                      '${a.deviationPercentage > 0 ? "+" : ""}${a.deviationPercentage.toStringAsFixed(1)}%',
                      style: TextStyle(color: alertColor, fontWeight: FontWeight.bold),
                    )),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: alertColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: alertColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          a.riskIndicator,
                          style: TextStyle(color: alertColor, fontWeight: FontWeight.bold, fontSize: 9),
                        ),
                      ),
                    ),
                    DataCell(
                      Container(
                        width: 320,
                        child: Text(
                          a.description,
                          style: const TextStyle(fontSize: 10, color: AppColors.textPrimary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 9.5,
          ),
        ),
      ],
    );
  }
}
