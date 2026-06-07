import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../state/navigation_provider.dart';
import '../state/dashboard_provider.dart';
import 'shared/sidebar.dart';
import 'shared/glass_card.dart';
import 'overview/screen.dart';
import 'ai_analytics/screen.dart';
import 'reports/screen.dart';

class ShellLayout extends ConsumerStatefulWidget {
  const ShellLayout({Key? key}) : super(key: key);

  @override
  ConsumerState<ShellLayout> createState() => _ShellLayoutState();
}

class _ShellLayoutState extends ConsumerState<ShellLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Widget _getActiveScreen(DashboardTab tab) {
    switch (tab) {
      case DashboardTab.overview:
        return const OverviewScreen();
      case DashboardTab.aiAnalytics:
        return const AIAnalyticsScreen();
      case DashboardTab.reports:
        return const ReportsScreen();
    }
  }

  void _showManualRecordDialog() {
    final clientController = TextEditingController();
    final amountController = TextEditingController();
    String selectedCategory = 'SaaS Subscriptions';
    String selectedStatus = 'Completed';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: GlassCard(
                blur: 25,
                opacity: 0.18,
                borderRadius: 20,
                padding: const EdgeInsets.all(24),
                borderColor: AppColors.neonCyan,
                child: Container(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'MANUAL RECORD INGESTION',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontSize: 18,
                              color: AppColors.neonCyan,
                            ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Client Name Input
                      TextField(
                        controller: clientController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Client Name',
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.neonCyan.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: AppColors.neonCyan),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Amount Input
                      TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Amount (\$)',
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.neonCyan.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: AppColors.neonCyan),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Category Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        dropdownColor: AppColors.backgroundSurface,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Metric Category',
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.neonCyan.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'SaaS Subscriptions', child: Text('SaaS Subscriptions')),
                          DropdownMenuItem(value: 'Enterprise API Access', child: Text('Enterprise API Access')),
                          DropdownMenuItem(value: 'Professional Consulting', child: Text('Professional Consulting')),
                          DropdownMenuItem(value: 'AI Training Nodes', child: Text('AI Training Nodes')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedCategory = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      // Status Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedStatus,
                        dropdownColor: AppColors.backgroundSurface,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Record Status',
                          labelStyle: const TextStyle(color: AppColors.textSecondary),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.neonCyan.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                          DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                          DropdownMenuItem(value: 'Flagged', child: Text('Flagged')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedStatus = val);
                          }
                        },
                      ),
                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            child: const Text('CANCEL', style: TextStyle(color: AppColors.textSecondary)),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.neonCyan,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('INGEST RECORD', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () {
                              final amount = double.tryParse(amountController.text) ?? 0.0;
                              if (clientController.text.isNotEmpty && amount > 0.0) {
                                ref.read(dashboardProvider.notifier).addManualRecord(
                                      clientName: clientController.text,
                                      category: selectedCategory,
                                      amount: amount,
                                      status: selectedStatus,
                                    );
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: AppColors.backgroundSurface,
                                    content: Text('Manual transaction successfully ingested!', style: TextStyle(color: AppColors.neonCyan)),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTab = ref.watch(navigationProvider);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final isTablet = MediaQuery.of(context).size.width >= 768 && MediaQuery.of(context).size.width < 1024;

    return Scaffold(
      key: _scaffoldKey,
      drawer: !isDesktop ? const ShellSidebar() : null,
      body: Row(
        children: [
          // Sidebar on Desktop
          if (isDesktop) const ShellSidebar(),
          
          // Main Body
          Expanded(
            child: Container(
              color: AppColors.backgroundObsidian,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Header bar
                    _buildTopHeader(isDesktop, isTablet),
                    
                    // Active Viewport
                    Expanded(
                      child: _getActiveScreen(activeTab),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(bool isDesktop, bool isTablet) {
    final dashboardState = ref.watch(dashboardProvider);

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      decoration: const BoxDecoration(
        color: AppColors.backgroundSurface,
        border: Border(
          bottom: BorderSide(color: Color(0x1A00F0FF)),
        ),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.neonCyan),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            const SizedBox(width: 8),
          ],
          
          // AI Operational Status Indicator
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.successGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.successGreen,
                      blurRadius: 6,
                      spreadRadius: 1,
                    )
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'AI CORES ACTIVE',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                    ),
              ),
            ],
          ),
          
          const Spacer(),
          
          // Timeframe select buttons (Desktop/Tablet only)
          if (isDesktop || isTablet) ...[
            Row(
              children: ['30D', '6M', '1Y'].map((tf) {
                final isSelected = dashboardState.activeTimeframe == tf;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    label: Text(tf, style: TextStyle(color: isSelected ? Colors.black : AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                    selected: isSelected,
                    onSelected: (_) {
                      ref.read(dashboardProvider.notifier).setTimeframe(tf);
                    },
                    selectedColor: AppColors.neonCyan,
                    backgroundColor: AppColors.backgroundObsidian,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: AppColors.neonCyan.withOpacity(isSelected ? 0.8 : 0.2)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(width: 16),
          ],

          // Refresh button
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.neonCyan.withOpacity(0.8)),
            tooltip: 'Reset mock data engine',
            onPressed: () {
              ref.read(dashboardProvider.notifier).refreshDataset();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: AppColors.backgroundSurface,
                  content: Text('Mock dataset successfully re-generated!', style: TextStyle(color: AppColors.neonCyan)),
                ),
              );
            },
          ),
          const SizedBox(width: 8),

          // Manual record ingest button
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 16, color: Colors.black),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonCyan,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            label: const Text('INGEST', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            onPressed: _showManualRecordDialog,
          ),
        ],
      ),
    );
  }
}
