import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/constants.dart';
import '../../core/utils/csv_parser.dart';
import '../../state/dashboard_provider.dart';
import '../../data/models/analytics_data.dart';
import 'glass_card.dart';

class DragDropUpload extends ConsumerStatefulWidget {
  const DragDropUpload({Key? key}) : super(key: key);

  @override
  ConsumerState<DragDropUpload> createState() => _DragDropUploadState();
}

class _DragDropUploadState extends ConsumerState<DragDropUpload> with SingleTickerProviderStateMixin {
  bool _isDragging = false;
  bool _isSuccess = false;
  String? _fileName;
  List<TransactionRecord> _parsedTransactions = [];
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _pickAndParseFile() async {
    ref.read(dashboardProvider.notifier).clearError();
    setState(() {
      _isSuccess = false;
      _parsedTransactions = [];
    });

    try {
      final FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'json'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final bytes = file.bytes;
        _fileName = file.name;

        if (bytes == null) {
          throw Exception('Failed to load file contents.');
        }

        final content = utf8.decode(bytes);
        List<TransactionRecord> parsed = [];

        if (file.extension == 'csv') {
          parsed = DataParser.parseCSV(content);
        } else if (file.extension == 'json') {
          parsed = DataParser.parseJSON(content);
        } else {
          throw Exception('Unsupported file format. Please upload CSV or JSON.');
        }

        if (parsed.isEmpty) {
          throw Exception('No valid transaction records found in file.');
        }

        setState(() {
          _isSuccess = true;
          _parsedTransactions = parsed;
        });

        // Trigger brief snackbar feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.backgroundSurface,
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: AppColors.neonCyan),
                const SizedBox(width: 10),
                Text(
                  'Successfully loaded ${parsed.length} transaction records!',
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      ref.read(dashboardProvider.notifier).setUploadError(e.toString());
      setState(() {
        _isSuccess = false;
      });
    }
  }

  void _applyImport(bool append) {
    if (_parsedTransactions.isEmpty) return;

    if (append) {
      ref.read(dashboardProvider.notifier).appendCustomData(_parsedTransactions);
    } else {
      ref.read(dashboardProvider.notifier).replaceDataset(_parsedTransactions);
    }

    setState(() {
      _isSuccess = false;
      _fileName = null;
      _parsedTransactions = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: _pickAndParseFile,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.backgroundSurface.withOpacity(0.4),
                  border: Border.all(
                    color: _isSuccess
                        ? AppColors.successGreen
                        : AppColors.neonCyan.withOpacity(0.3 + (_pulseController.value * 0.4)),
                    width: _isSuccess ? 1.5 : 1.0,
                  ),
                  boxShadow: _isSuccess
                      ? [
                          BoxShadow(
                            color: AppColors.successGreen.withOpacity(0.08),
                            blurRadius: 15,
                            spreadRadius: 1,
                          )
                        ]
                      : [
                          BoxShadow(
                            color: AppColors.neonCyan.withOpacity(0.04 * _pulseController.value),
                            blurRadius: 20,
                            spreadRadius: 2,
                          )
                        ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isSuccess ? Icons.cloud_done : Icons.cloud_upload_outlined,
                        size: 44,
                        color: _isSuccess ? AppColors.successGreen : AppColors.neonCyan,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _isSuccess ? 'File Parsed Successfully!' : 'Drag & Drop CSV / JSON or Click to Browse',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: _isSuccess ? AppColors.successGreen : AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isSuccess
                            ? '$_fileName (${_parsedTransactions.length} records)'
                            : 'Supports standard business metric layouts',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        
        // Show validation error if any
        if (dashboardState.errorMessage != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.dangerRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.dangerRed.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.dangerRed, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    dashboardState.errorMessage!,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 16),
                  onPressed: () => ref.read(dashboardProvider.notifier).clearError(),
                )
              ],
            ),
          ),
        ],

        // Show parsing action buttons & data preview table
        if (_isSuccess && _parsedTransactions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add, color: AppColors.neonCyan),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.neonCyan),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  label: const Text('APPEND DATA', style: TextStyle(color: AppColors.neonCyan, fontWeight: FontWeight.bold)),
                  onPressed: () => _applyImport(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.swap_horiz, color: Colors.black),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonCyan,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  label: const Text('REPLACE DATASET', style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => _applyImport(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'DATASET PREVIEW (TOP 3)',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.2,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          GlassCard(
            padding: EdgeInsets.zero,
            blur: 10,
            opacity: 0.08,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 38,
                dataRowHeight: 44,
                headingRowColor: MaterialStateProperty.all(AppColors.backgroundSurface.withOpacity(0.3)),
                columns: const [
                  DataColumn(label: Text('Client', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                  DataColumn(label: Text('Category', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                  DataColumn(label: Text('Amount', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                  DataColumn(label: Text('Status', style: TextStyle(color: AppColors.neonCyan, fontSize: 11))),
                ],
                rows: _parsedTransactions.take(3).map((txn) {
                  return DataRow(
                    cells: [
                      DataCell(Text(txn.clientName, style: const TextStyle(fontSize: 11, color: AppColors.textPrimary))),
                      DataCell(Text(txn.category, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary))),
                      DataCell(Text('\$${txn.amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: AppColors.successGreen))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: txn.status == 'Flagged'
                                ? AppColors.dangerRed.withOpacity(0.1)
                                : AppColors.successGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            txn.status,
                            style: TextStyle(
                              fontSize: 9,
                              color: txn.status == 'Flagged' ? AppColors.dangerRed : AppColors.successGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
