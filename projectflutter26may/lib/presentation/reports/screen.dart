import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../core/utils/pdf_generator.dart';
import '../../core/utils/downloader.dart';
import '../../core/utils/csv_parser.dart';
import '../../state/dashboard_provider.dart';
import '../shared/glass_card.dart';
import '../shared/drag_drop_upload.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTimeRange? _selectedDateRange;
  String _selectedReportType = 'Monthly Summary';
  bool _isGenerating = false;

  final List<Map<String, dynamic>> _reportTypes = [
    {
      'title': 'Monthly Business Summary',
      'desc': 'Aggregated operational metrics, client revenues, and seasonal stability indexes.',
      'type': 'Monthly Summary',
      'icon': Icons.summarize_outlined,
      'color': AppColors.neonCyan,
    },
    {
      'title': 'Performance Analytics',
      'desc': 'Granular segment profitability, conversion spikes, and anomaly timeline mappings.',
      'type': 'Performance Analytics',
      'icon': Icons.insights_outlined,
      'color': AppColors.electricBlue,
    },
    {
      'title': 'AI Insight Summary',
      'desc': 'Neural network prediction models, forecasting indices, and automated action logs.',
      'type': 'AI Insight Summary',
      'icon': Icons.psychology_outlined,
      'color': AppColors.neonPink,
    },
    {
      'title': 'Revenue Trend Deep-Dive',
      'desc': 'Chronological timeline metrics, compound monthly growth metrics, and outliers.',
      'type': 'Revenue Trend Deep-Dive',
      'icon': Icons.trending_up_outlined,
      'color': AppColors.cyberPurple,
    },
  ];

  final List<Map<String, String>> _archivedReports = [
    {'code': 'REP-902A', 'title': 'Q1 Neural Conversion Metrics', 'type': 'Performance Analytics', 'date': '2026-05-18', 'size': '412 KB'},
    {'code': 'REP-901D', 'title': 'Monthly SaaS Subscriptions Yield', 'type': 'Monthly Summary', 'date': '2026-05-12', 'size': '380 KB'},
    {'code': 'REP-894C', 'title': 'AI Anomaly Forecast logs', 'type': 'AI Insight Summary', 'date': '2026-05-02', 'size': '512 KB'},
  ];

  Future<void> _generatePDF(String title, String type) async {
    setState(() => _isGenerating = true);
    
    // Simulate high-tech compilation latency
    await Future.delayed(const Duration(milliseconds: 1400));
    
    try {
      final dataset = ref.read(dashboardProvider).dataset;
      final bytes = await PDFGenerator.generateBusinessReport(dataset, title);
      
      final formattedDate = DateFormat('yyyyMMdd').format(DateTime.now());
      final safeTitle = title.replaceAll(' ', '_').toLowerCase();
      final fileName = 'insightforge_${safeTitle}_$formattedDate.pdf';
      
      await FileDownloader.downloadFile(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'application/pdf',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.backgroundSurface,
          content: Row(
            children: [
              const Icon(Icons.verified, color: AppColors.neonCyan),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Successfully compiled $fileName! Ready for storage.',
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.dangerRed.withOpacity(0.9),
          content: Text('Failed to compile PDF Report: $e'),
        ),
      );
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _triggerTemplateDownload(bool isCSV) {
    final templateContent = isCSV ? DataParser.getCSVSampleTemplate() : DataParser.getJSONSampleTemplate();
    final bytes = Uint8List.fromList(templateContent.codeUnits);
    final fileName = isCSV ? 'insightforge_template.csv' : 'insightforge_template.json';
    final mimeType = isCSV ? 'text/csv' : 'application/json';

    FileDownloader.downloadFile(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.backgroundSurface,
        content: Text('Sample $fileName downloaded successfully!', style: const TextStyle(color: AppColors.neonCyan)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderTitle(context),
              const SizedBox(height: 24),

              if (_isGenerating) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.neonCyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.neonCyan.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: AppColors.neonCyan, strokeWidth: 2),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'AI compilation engine active. Rendering vectors & summaries...',
                        style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Main Responsive Split
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Generate cards & History (60% width)
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _buildReportCardsGrid(2),
                          const SizedBox(height: 24),
                          _buildHistorySection(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Ingestion / Upload system (40% width)
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildDataIngestionSection(),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildReportCardsGrid(1),
                    const SizedBox(height: 24),
                    _buildDataIngestionSection(),
                    const SizedBox(height: 24),
                    _buildHistorySection(),
                  ],
                ),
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
          'REPORT GENERATION & INGESTION',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Compile PDF business matrices, customize parameters, and upload telemetry.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ],
    );
  }

  Widget _buildReportCardsGrid(int crossAxisCount) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _reportTypes.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final r = _reportTypes[index];
        final col = r['color'] as Color;

        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: col.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: col.withOpacity(0.2)),
                    ),
                    child: Icon(r['icon'] as IconData, color: col, size: 18),
                  ),
                  IconButton(
                    icon: Icon(Icons.download, color: col, size: 20),
                    tooltip: 'Generate PDF',
                    onPressed: () => _generatePDF(r['title'] as String, r['type'] as String),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                r['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  r['desc'] as String,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistorySection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ARCHIVED COMPILATION HISTORY',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 38,
              dataRowHeight: 46,
              columns: const [
                DataColumn(label: Text('Code', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                DataColumn(label: Text('Report Title', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                DataColumn(label: Text('Segment', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                DataColumn(label: Text('Compiled Date', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                DataColumn(label: Text('File Size', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
              ],
              rows: _archivedReports.map((r) {
                return DataRow(
                  cells: [
                    DataCell(Text(r['code']!, style: const TextStyle(fontFamily: 'Share Tech Mono', fontSize: 11))),
                    DataCell(Text(r['title']!, style: const TextStyle(color: AppColors.textPrimary, fontSize: 11))),
                    DataCell(Text(r['type']!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))),
                    DataCell(Text(r['date']!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))),
                    DataCell(Text(r['size']!, style: const TextStyle(color: AppColors.successGreen, fontSize: 11))),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataIngestionSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DATA MANAGEMENT HUB',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0),
          ),
          const SizedBox(height: 6),
          const Text(
            'Upload telemetry datasets to dynamically adjust overview KPI matrices.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 9.5),
          ),
          const SizedBox(height: 16),
          
          // DragDropUpload UI
          const DragDropUpload(),
          
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          const Text(
            'TELEMETRY DATASET TEMPLATES',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          
          // Template download triggers
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.table_chart_outlined, color: AppColors.neonCyan, size: 16),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0x3300F0FF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  label: const Text('SAMPLE.CSV', style: TextStyle(color: AppColors.neonCyan, fontSize: 11, fontWeight: FontWeight.bold)),
                  onPressed: () => _triggerTemplateDownload(true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.code, color: AppColors.neonPink, size: 16),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0x33FE00F2)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  label: const Text('SAMPLE.JSON', style: TextStyle(color: AppColors.neonPink, fontSize: 11, fontWeight: FontWeight.bold)),
                  onPressed: () => _triggerTemplateDownload(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
