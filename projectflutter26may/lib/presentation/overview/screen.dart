import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../state/dashboard_provider.dart';
import '../shared/glass_card.dart';
import 'widgets/kpi_card.dart';
import 'widgets/charts/revenue_line_chart.dart';
import 'widgets/charts/category_donut_chart.dart';
import 'widgets/charts/growth_area_chart.dart';
import 'widgets/charts/monthly_bar_chart.dart';
import 'widgets/charts/radial_ai_gauge.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({Key? key}) : super(key: key);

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
              // Welcome / Header Title
              _buildHeaderTitle(context),
              const SizedBox(height: 24),

              // 1. KPI Counters Grid
              _buildKPIGrid(dataset, isDesktop, isTablet),
              const SizedBox(height: 24),

              // 2. Charts Section
              _buildChartsSection(dataset, isDesktop, isTablet),
              const SizedBox(height: 24),

              // 3. Lower Widgets (Live Activity Feed & AI Insights)
              _buildLowerGrid(context, dataset, isDesktop, isTablet),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderTitle(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ANALYTICS ENGINE',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Realtime insights and neural business patterns overview.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKPIGrid(dynamic dataset, bool isDesktop, bool isTablet) {
    final int crossAxisCount = isDesktop ? 6 : (isTablet ? 3 : 1);
    final double childAspectRatio = isDesktop ? 1.35 : (isTablet ? 1.4 : 2.5);

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      children: [
        KPICard(
          label: 'Total Revenue',
          value: dataset.totalRevenue,
          prefix: '\$',
          growth: dataset.growthPercentage,
          icon: Icons.attach_money,
          iconColor: AppColors.neonCyan,
        ),
        KPICard(
          label: 'Active Users',
          value: dataset.activeUsers,
          growth: 14.2,
          icon: Icons.people_outline,
          iconColor: AppColors.electricBlue,
        ),
        KPICard(
          label: 'Monthly Profit',
          value: dataset.monthlyProfit,
          prefix: '\$',
          growth: 8.4,
          icon: Icons.trending_up,
          iconColor: AppColors.neonPink,
        ),
        KPICard(
          label: 'AI Perf. Score',
          value: dataset.aiPerformanceScore,
          suffix: '%',
          growth: 1.2,
          icon: Icons.psychology,
          iconColor: AppColors.cyberPurple,
          fractionDigits: 1,
        ),
        KPICard(
          label: 'Growth Rate',
          value: dataset.growthPercentage,
          suffix: '%',
          growth: dataset.growthPercentage * 0.1,
          icon: Icons.speed,
          iconColor: AppColors.successGreen,
          fractionDigits: 1,
        ),
        KPICard(
          label: 'Conversion Rate',
          value: dataset.conversionRate,
          suffix: '%',
          growth: 22.4,
          icon: Icons.ads_click,
          iconColor: AppColors.warningOrange,
          fractionDigits: 2,
        ),
      ],
    );
  }

  Widget _buildChartsSection(dynamic dataset, bool isDesktop, bool isTablet) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Revenue Trend Line Chart (60% width)
          Expanded(
            flex: 3,
            child: GlassCard(
              blur: 15,
              opacity: 0.12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildChartHeader('REVENUE TIMELINE TRENDS', 'Daily monetary patterns over 30 days'),
                  const SizedBox(height: 24),
                  Container(height: 250, child: RevenueLineChart(data: dataset.revenueTrend)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          // Category Donut Chart (40% width)
          Expanded(
            flex: 2,
            child: GlassCard(
              blur: 15,
              opacity: 0.12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildChartHeader('PRODUCT SEGMENT SHARE', 'Allocation of revenues across modules'),
                  const SizedBox(height: 24),
                  Container(height: 250, child: CategoryDonutChart(metrics: dataset.categoryMetrics)),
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
                _buildChartHeader('REVENUE TIMELINE TRENDS', 'Daily monetary patterns over 30 days'),
                const SizedBox(height: 24),
                Container(height: 200, child: RevenueLineChart(data: dataset.revenueTrend)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildChartHeader('PRODUCT SEGMENT SHARE', 'Allocation of revenues across modules'),
                const SizedBox(height: 24),
                Container(height: 230, child: CategoryDonutChart(metrics: dataset.categoryMetrics)),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildLowerGrid(BuildContext context, dynamic dataset, bool isDesktop, bool isTablet) {
    final int crossAxisCount = isDesktop ? 3 : 1;
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isDesktop ? 1.4 : 1.6,
      ),
      children: [
        // User Growth Area Chart
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChartHeader('USER GROWTH FLOWS', 'Accumulated active accounts stream'),
              const SizedBox(height: 20),
              Expanded(child: GrowthAreaChart(data: dataset.userGrowthTrend)),
            ],
          ),
        ),
        // Monthly Bar Chart
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChartHeader('MONTHLY ENTERPRISE REVENUE', 'Gross monthly yield performance'),
              const SizedBox(height: 20),
              Expanded(child: MonthlyBarChart(data: dataset.monthlyBarMetrics)),
            ],
          ),
        ),
        // AI score dial + Mini Feed
        GlassCard(
          child: Row(
            children: [
              Expanded(
                flex: 11,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    RadialAIGauge(score: dataset.aiPerformanceScore),
                    const SizedBox(height: 12),
                    const Text(
                      'AI ENGINE ACCURACY',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textPrimary, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Operational clusters stable',
                      style: TextStyle(fontSize: 9, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(width: 20),
              Expanded(
                flex: 13,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'LIVE FEEDLOGS',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _buildMiniLogItem('NovaTech SaaS purchase', 'TXN-90211', true),
                    const SizedBox(height: 6),
                    _buildMiniLogItem('Anomaly detected Region East', 'A-9082', false),
                    const SizedBox(height: 6),
                    _buildMiniLogItem('HoloGrid Consulting pending', 'TXN-90208', true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChartHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniLogItem(String title, String code, bool isSuccess) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface.withOpacity(0.4),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: isSuccess ? AppColors.successGreen : AppColors.dangerRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 8.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Code: $code',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 7.5),
          ),
        ],
      ),
    );
  }
}
