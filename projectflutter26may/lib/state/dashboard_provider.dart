import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/analytics_data.dart';
import '../data/mock_engine.dart';

class DashboardState {
  final FullAnalyticsDataset dataset;
  final String activeCategoryFilter;
  final bool isLoading;
  final String? errorMessage;
  final String activeTimeframe; // '30D', '6M', '1Y'

  DashboardState({
    required this.dataset,
    this.activeCategoryFilter = 'All',
    this.isLoading = false,
    this.errorMessage,
    this.activeTimeframe = '30D',
  });

  DashboardState copyWith({
    FullAnalyticsDataset? dataset,
    String? activeCategoryFilter,
    bool? isLoading,
    String? errorMessage,
    String? activeTimeframe,
  }) {
    return DashboardState(
      dataset: dataset ?? this.dataset,
      activeCategoryFilter: activeCategoryFilter ?? this.activeCategoryFilter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      activeTimeframe: activeTimeframe ?? this.activeTimeframe,
    );
  }
}

class DashboardNotifier extends Notifier<DashboardState> {
  @override
  DashboardState build() {
    return DashboardState(dataset: MockDataEngine.generateDataset());
  }

  // Regenerates mock data
  void refreshDataset() {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    // Simulate loading delay for premium futuristic loaders
    Future.delayed(const Duration(milliseconds: 600), () {
      state = DashboardState(
        dataset: MockDataEngine.generateDataset(),
        activeCategoryFilter: 'All',
        activeTimeframe: state.activeTimeframe,
      );
    });
  }

  // Appends imported transaction records
  void appendCustomData(List<TransactionRecord> imported) {
    if (imported.isEmpty) return;
    
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    Future.delayed(const Duration(milliseconds: 800), () {
      final updatedDataset = MockDataEngine.integrateCustomDataset(imported, state.dataset);
      state = state.copyWith(
        dataset: updatedDataset,
        isLoading: false,
        errorMessage: null,
      );
    });
  }

  // Overwrites existing dataset completely with imported custom entries
  void replaceDataset(List<TransactionRecord> imported) {
    if (imported.isEmpty) return;
    
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    Future.delayed(const Duration(milliseconds: 800), () {
      final baseDataset = MockDataEngine.generateDataset();
      final overwrittenDataset = MockDataEngine.integrateCustomDataset(imported, baseDataset.copyWith(
        totalRevenue: 0.0,
        activeUsers: 2500,
        transactions: [],
        categoryMetrics: [],
      ));
      
      state = state.copyWith(
        dataset: overwrittenDataset,
        isLoading: false,
        errorMessage: null,
      );
    });
  }

  // Manually adds a transaction record
  void addManualRecord({
    required String clientName,
    required String category,
    required double amount,
    required String status,
  }) {
    final newTxn = TransactionRecord(
      id: 'TXN-${10000 + Random().nextInt(90000)}',
      timestamp: DateTime.now(),
      clientName: clientName,
      category: category,
      amount: amount,
      status: status,
    );

    final updatedDataset = MockDataEngine.integrateCustomDataset([newTxn], state.dataset);
    state = state.copyWith(dataset: updatedDataset);
  }

  // Set category filter
  void setCategoryFilter(String category) {
    state = state.copyWith(activeCategoryFilter: category);
  }

  // Set timeframe filter
  void setTimeframe(String timeframe) {
    state = state.copyWith(activeTimeframe: timeframe);
  }

  // Trigger custom errors for upload validation
  void setUploadError(String message) {
    state = state.copyWith(errorMessage: message);
  }

  // Clear errors
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final dashboardProvider = NotifierProvider<DashboardNotifier, DashboardState>(() {
  return DashboardNotifier();
});
