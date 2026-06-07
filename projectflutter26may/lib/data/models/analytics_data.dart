import 'dart:math';

class DailyMetric {
  final DateTime date;
  final double value;

  DailyMetric({required this.date, required this.value});
}

class TransactionRecord {
  final String id;
  final DateTime timestamp;
  final String clientName;
  final String category;
  final double amount;
  final String status; // Completed, Pending, Flagged

  TransactionRecord({
    required this.id,
    required this.timestamp,
    required this.clientName,
    required this.category,
    required this.amount,
    required this.status,
  });

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    return TransactionRecord(
      id: json['id'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toString()),
      clientName: json['clientName'] ?? '',
      category: json['category'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'Completed',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'clientName': clientName,
    'category': category,
    'amount': amount,
    'status': status,
  };
}

class AnomalyRecord {
  final String id;
  final DateTime date;
  final String metricName;
  final double expectedValue;
  final double actualValue;
  final double deviationPercentage;
  final String riskIndicator; // HIGH, MEDIUM, LOW
  final String description;

  AnomalyRecord({
    required this.id,
    required this.date,
    required this.metricName,
    required this.expectedValue,
    required this.actualValue,
    required this.deviationPercentage,
    required this.riskIndicator,
    required this.description,
  });
}

class AIInsight {
  final String id;
  final String text;
  final String type; // risk, info, trend, success
  final String timeText;
  final double impactScore; // 0.0 to 10.0

  AIInsight({
    required this.id,
    required this.text,
    required this.type,
    required this.timeText,
    required this.impactScore,
  });
}

class ScatterPointData {
  final double x; // Conversion Rate (%)
  final double y; // Average Order Value ($)
  final String label;

  ScatterPointData({required this.x, required this.y, required this.label});
}

class CategoryMetric {
  final String category;
  final double amount;
  final double percentage;

  CategoryMetric({
    required this.category,
    required this.amount,
    required this.percentage,
  });
}

class BusinessReport {
  final String id;
  final String title;
  final String type; // AI Performance, Monthly Summary, Revenue Trend
  final DateTime dateCreated;
  final String size;
  final String format; // PDF, XLSX, JSON

  BusinessReport({
    required this.id,
    required this.title,
    required this.type,
    required this.dateCreated,
    required this.size,
    required this.format,
  });
}

class FullAnalyticsDataset {
  final double totalRevenue;
  final double activeUsers;
  final double monthlyProfit;
  final double aiPerformanceScore;
  final double growthPercentage;
  final double conversionRate;

  final List<DailyMetric> revenueTrend;
  final List<DailyMetric> userGrowthTrend;
  final List<CategoryMetric> categoryMetrics;
  final List<TransactionRecord> transactions;
  final List<AnomalyRecord> anomalies;
  final List<AIInsight> insights;
  final List<ScatterPointData> scatterPoints;
  final List<DailyMetric> monthlyBarMetrics;

  FullAnalyticsDataset({
    required this.totalRevenue,
    required this.activeUsers,
    required this.monthlyProfit,
    required this.aiPerformanceScore,
    required this.growthPercentage,
    required this.conversionRate,
    required this.revenueTrend,
    required this.userGrowthTrend,
    required this.categoryMetrics,
    required this.transactions,
    required this.anomalies,
    required this.insights,
    required this.scatterPoints,
    required this.monthlyBarMetrics,
  });

  // Helper to copy and update
  FullAnalyticsDataset copyWith({
    double? totalRevenue,
    double? activeUsers,
    double? monthlyProfit,
    double? aiPerformanceScore,
    double? growthPercentage,
    double? conversionRate,
    List<DailyMetric>? revenueTrend,
    List<DailyMetric>? userGrowthTrend,
    List<CategoryMetric>? categoryMetrics,
    List<TransactionRecord>? transactions,
    List<AnomalyRecord>? anomalies,
    List<AIInsight>? insights,
    List<ScatterPointData>? scatterPoints,
    List<DailyMetric>? monthlyBarMetrics,
  }) {
    return FullAnalyticsDataset(
      totalRevenue: totalRevenue ?? this.totalRevenue,
      activeUsers: activeUsers ?? this.activeUsers,
      monthlyProfit: monthlyProfit ?? this.monthlyProfit,
      aiPerformanceScore: aiPerformanceScore ?? this.aiPerformanceScore,
      growthPercentage: growthPercentage ?? this.growthPercentage,
      conversionRate: conversionRate ?? this.conversionRate,
      revenueTrend: revenueTrend ?? this.revenueTrend,
      userGrowthTrend: userGrowthTrend ?? this.userGrowthTrend,
      categoryMetrics: categoryMetrics ?? this.categoryMetrics,
      transactions: transactions ?? this.transactions,
      anomalies: anomalies ?? this.anomalies,
      insights: insights ?? this.insights,
      scatterPoints: scatterPoints ?? this.scatterPoints,
      monthlyBarMetrics: monthlyBarMetrics ?? this.monthlyBarMetrics,
    );
  }
}
