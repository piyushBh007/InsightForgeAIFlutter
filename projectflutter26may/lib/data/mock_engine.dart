import 'dart:math';
import 'models/analytics_data.dart';

class MockDataEngine {
  static final Random _random = Random();

  static FullAnalyticsDataset generateDataset() {
    final now = DateTime.now();
    final List<DailyMetric> revenueTrend = [];
    final List<DailyMetric> userTrend = [];
    final List<DailyMetric> monthlyBarMetrics = [];

    // 1. Generate 30 days of Revenue and User trends
    double initialRevenue = 28000.0;
    double initialUsers = 12000.0;

    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      
      // Introduce weekly seasonality (Saturdays/Sundays are lower)
      double seasonality = (date.weekday == 6 || date.weekday == 7) ? 0.75 : 1.05;
      
      // Multi-day growth factor with minor random noise
      double growthFactor = 1.0 + (0.005 * (30 - i)) + (_random.nextDouble() * 0.1 - 0.04);
      
      double dailyRevenue = initialRevenue * growthFactor * seasonality;
      double dailyUsers = initialUsers + (i * 150) + _random.nextInt(300) - 100;
      
      // Inject some intentional anomalies
      if (i == 18) {
        dailyRevenue *= 0.6; // Heavy dip
      } else if (i == 5) {
        dailyRevenue *= 1.45; // Sudden spike
      }

      revenueTrend.add(DailyMetric(date: date, value: dailyRevenue));
      userTrend.add(DailyMetric(date: date, value: dailyUsers));
    }

    // 2. Generate 6 months of bar metrics (for monthly breakdown)
    for (int i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      double monthlyPerf = 320000.0 + (_random.nextDouble() * 150000.0 - 50000.0);
      monthlyBarMetrics.add(DailyMetric(date: monthDate, value: monthlyPerf));
    }

    // 3. Category breakdown metrics
    final List<CategoryMetric> categoryMetrics = [
      CategoryMetric(category: 'SaaS Subscriptions', amount: 358400.0, percentage: 48.0),
      CategoryMetric(category: 'Enterprise API Access', amount: 201600.0, percentage: 27.0),
      CategoryMetric(category: 'Professional Consulting', amount: 112000.0, percentage: 15.0),
      CategoryMetric(category: 'AI Training Nodes', amount: 74600.0, percentage: 10.0),
    ];

    // 4. Custom Anomaly List
    final List<AnomalyRecord> anomalies = [
      AnomalyRecord(
        id: 'A-9082',
        date: now.subtract(const Duration(days: 18)),
        metricName: 'Daily Net Revenue',
        expectedValue: 31200.0,
        actualValue: 18720.0,
        deviationPercentage: -40.0,
        riskIndicator: 'HIGH',
        description: 'Sudden revenue dip detected. Identified API Gateway downtime in Region East (184 mins).',
      ),
      AnomalyRecord(
        id: 'A-9281',
        date: now.subtract(const Duration(days: 5)),
        metricName: 'Direct Conversion Rate',
        expectedValue: 3.2,
        actualValue: 4.64,
        deviationPercentage: 45.0,
        riskIndicator: 'LOW',
        description: 'Significant positive spike. Triggered by cyber-promotion campaign and major tech newsletter feature.',
      ),
      AnomalyRecord(
        id: 'A-9411',
        date: now.subtract(const Duration(days: 2)),
        metricName: 'User Engagement Span',
        expectedValue: 24.5,
        actualValue: 18.2,
        deviationPercentage: -25.7,
        riskIndicator: 'MEDIUM',
        description: 'Performance slowdown in authentication modules caused high user bounce rates on mobile.',
      ),
    ];

    // 5. Dynamic AI Recommendations & Insights
    final List<AIInsight> insights = [
      AIInsight(
        id: 'IN-01',
        text: 'Revenue growth slowing in Region East. Customer acquisition costs rose by 14.5% due to high ad bidding.',
        type: 'risk',
        timeText: '12 mins ago',
        impactScore: 8.4,
      ),
      AIInsight(
        id: 'IN-02',
        text: 'Customer retention increased by 12% following deployment of the automated AI response assistant.',
        type: 'success',
        timeText: '1 hour ago',
        impactScore: 9.1,
      ),
      AIInsight(
        id: 'IN-03',
        text: 'AI predicts strong sales next month with 92% confidence, driven by enterprise renewals.',
        type: 'trend',
        timeText: '3 hours ago',
        impactScore: 7.8,
      ),
      AIInsight(
        id: 'IN-04',
        text: 'Product category performance declining for "AI Training Nodes". Market competition has intensified.',
        type: 'info',
        timeText: '5 hours ago',
        impactScore: 6.2,
      ),
    ];

    // 6. Realistic Transactions
    final List<TransactionRecord> transactions = [
      TransactionRecord(
        id: 'TXN-90211',
        timestamp: now.subtract(const Duration(minutes: 4)),
        clientName: 'NovaTech Solutions',
        category: 'SaaS Subscriptions',
        amount: 12450.00,
        status: 'Completed',
      ),
      TransactionRecord(
        id: 'TXN-90210',
        timestamp: now.subtract(const Duration(minutes: 24)),
        clientName: 'AeroDynamics Inc',
        category: 'Enterprise API Access',
        amount: 8900.00,
        status: 'Completed',
      ),
      TransactionRecord(
        id: 'TXN-90209',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 12)),
        clientName: 'Apex Quantum Lab',
        category: 'AI Training Nodes',
        amount: 14500.00,
        status: 'Flagged',
      ),
      TransactionRecord(
        id: 'TXN-90208',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 5)),
        clientName: 'HoloGrid Media',
        category: 'Professional Consulting',
        amount: 3200.00,
        status: 'Pending',
      ),
      TransactionRecord(
        id: 'TXN-90207',
        timestamp: now.subtract(const Duration(hours: 4, minutes: 45)),
        clientName: 'Chronos Logistics',
        category: 'SaaS Subscriptions',
        amount: 6700.00,
        status: 'Completed',
      ),
    ];

    // 7. Interactive Scatterplot points
    final List<ScatterPointData> scatterPoints = [
      ScatterPointData(x: 1.8, y: 120.0, label: 'Standard Users'),
      ScatterPointData(x: 2.2, y: 150.0, label: 'Direct Referrals'),
      ScatterPointData(x: 3.5, y: 320.0, label: 'Enterprise Premium'),
      ScatterPointData(x: 4.1, y: 450.0, label: 'SaaS API Integrations'),
      ScatterPointData(x: 2.9, y: 220.0, label: 'Cyber Deals Segment'),
      ScatterPointData(x: 1.2, y: 80.0, label: 'Legacy Accounts'),
      ScatterPointData(x: 4.8, y: 550.0, label: 'High Value Targets'),
    ];

    // Calculate core KPIs
    double totalRevenue = categoryMetrics.fold(0.0, (prev, element) => prev + element.amount);
    double activeUsers = userTrend.last.value;
    double monthlyProfit = totalRevenue * 0.765; // ~76.5% profit margin
    double aiPerformanceScore = 98.4;
    double growthPercentage = 18.2;
    double conversionRate = 3.64;

    return FullAnalyticsDataset(
      totalRevenue: totalRevenue,
      activeUsers: activeUsers,
      monthlyProfit: monthlyProfit,
      aiPerformanceScore: aiPerformanceScore,
      growthPercentage: growthPercentage,
      conversionRate: conversionRate,
      revenueTrend: revenueTrend,
      userGrowthTrend: userTrend,
      categoryMetrics: categoryMetrics,
      transactions: transactions,
      anomalies: anomalies,
      insights: insights,
      scatterPoints: scatterPoints,
      monthlyBarMetrics: monthlyBarMetrics,
    );
  }

  // Recalculates all high-level metrics when custom datasets are uploaded
  static FullAnalyticsDataset integrateCustomDataset(List<TransactionRecord> customTxns, FullAnalyticsDataset original) {
    if (customTxns.isEmpty) return original;

    // Recalculate based on custom transactions
    double totalRevenue = customTxns.fold(0.0, (prev, element) => prev + element.amount);
    double monthlyProfit = totalRevenue * 0.724; // customized profit margin
    double activeUsers = original.activeUsers + (customTxns.length * 25);
    double conversionRate = min(6.5, max(1.2, 3.0 + (customTxns.length * 0.05)));

    // Categorize
    Map<String, double> categories = {};
    for (var txn in customTxns) {
      categories[txn.category] = (categories[txn.category] ?? 0.0) + txn.amount;
    }
    
    double totalCategoryAmt = categories.values.fold(0.0, (prev, val) => prev + val);
    List<CategoryMetric> newCategories = categories.entries.map((entry) {
      double percent = totalCategoryAmt > 0 ? (entry.value / totalCategoryAmt) * 100 : 0.0;
      return CategoryMetric(category: entry.key, amount: entry.value, percentage: double.parse(percent.toStringAsFixed(1)));
    }).toList();

    if (newCategories.isEmpty) {
      newCategories = original.categoryMetrics;
    }

    // Reconstruct revenue timeline
    List<DailyMetric> newRevTrend = [];
    final now = DateTime.now();
    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      // Accumulate transactions for this date
      double dailyAmt = customTxns
          .where((t) => t.timestamp.year == date.year && t.timestamp.month == date.month && t.timestamp.day == date.day)
          .fold(0.0, (prev, t) => prev + t.amount);
      
      // Fallback to random distribution if empty
      if (dailyAmt == 0.0) {
        dailyAmt = (totalRevenue / 30) * (0.8 + _random.nextDouble() * 0.4);
      }
      newRevTrend.add(DailyMetric(date: date, value: dailyAmt));
    }

    return original.copyWith(
      totalRevenue: totalRevenue,
      monthlyProfit: monthlyProfit,
      activeUsers: activeUsers,
      conversionRate: conversionRate,
      categoryMetrics: newCategories,
      revenueTrend: newRevTrend,
      transactions: [...customTxns, ...original.transactions].take(10).toList(),
      aiPerformanceScore: min(100.0, max(80.0, 92.4 + (customTxns.length * 0.15))),
    );
  }
}
