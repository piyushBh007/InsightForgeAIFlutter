import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../data/models/analytics_data.dart';

class PDFGenerator {
  static Future<Uint8List> generateBusinessReport(FullAnalyticsDataset dataset, String reportTitle) async {
    final pdf = pw.Document();

    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final countFormat = NumberFormat.compact();
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          // Uses standard PDF Helvetica fallback fonts
        ),
        build: (pw.Context context) {
          return [
            // Report Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'INSIGHTFORGE AI',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#00F0FF'),
                      ),
                    ),
                    pw.Text(
                      'Premium Business Intelligence Summary',
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Generated: ${dateFormat.format(DateTime.now())}',
                      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      'Scope: Last 30 Days Timeline',
                      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                    ),
                  ],
                ),
              ],
            ),
            pw.Divider(color: PdfColors.grey300, thickness: 1, height: 20),

            pw.SizedBox(height: 10),
            pw.Text(
              reportTitle.toUpperCase(),
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900),
            ),
            pw.SizedBox(height: 15),

            // Key Performance Indicators Grid
            pw.GridView(
              crossAxisCount: 3,
              childAspectRatio: 2.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildPdfKpiCard('TOTAL REVENUE', currencyFormat.format(dataset.totalRevenue)),
                _buildPdfKpiCard('ACTIVE USERS', countFormat.format(dataset.activeUsers)),
                _buildPdfKpiCard('NET PROFIT (EST.)', currencyFormat.format(dataset.monthlyProfit)),
                _buildPdfKpiCard('AI PERFORMANCE', '${dataset.aiPerformanceScore.toStringAsFixed(1)}%'),
                _buildPdfKpiCard('REVENUE GROWTH', '+${dataset.growthPercentage.toStringAsFixed(1)}%'),
                _buildPdfKpiCard('CONVERSION RATE', '${dataset.conversionRate.toStringAsFixed(2)}%'),
              ],
            ),

            pw.SizedBox(height: 25),
            pw.Text(
              'ACTIVE AI INSIGHTS & ANOMALIES',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800),
            ),
            pw.SizedBox(height: 8),

            // AI Insights List
            ...dataset.insights.take(3).map((insight) {
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#F8FAFC'),
                  border: pw.Border(left: pw.BorderSide(color: PdfColor.fromHex('#00F0FF'), width: 3)),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      margin: const pw.EdgeInsets.only(right: 6),
                      child: pw.Text('🤖', style: const pw.TextStyle(fontSize: 12)),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        insight.text,
                        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            pw.SizedBox(height: 20),
            pw.Text(
              'ANOMALY MONITORING REPORT',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800),
            ),
            pw.SizedBox(height: 8),

            // Anomaly Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey200, width: 0.5),
              columnWidths: {
                0: const pw.FlexColumnWidth(1.2),
                1: const pw.FlexColumnWidth(2.5),
                2: const pw.FlexColumnWidth(1.2),
                3: const pw.FlexColumnWidth(1.0),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildPdfTableHeader('Metric'),
                    _buildPdfTableHeader('Trigger Summary'),
                    _buildPdfTableHeader('Deviation'),
                    _buildPdfTableHeader('Risk'),
                  ],
                ),
                ...dataset.anomalies.map((anomaly) {
                  return pw.TableRow(
                    children: [
                      _buildPdfTableCell(anomaly.metricName),
                      _buildPdfTableCell(anomaly.description),
                      _buildPdfTableCell('${anomaly.deviationPercentage > 0 ? "+" : ""}${anomaly.deviationPercentage.toStringAsFixed(1)}%'),
                      _buildPdfTableCell(
                        anomaly.riskIndicator,
                        textColor: anomaly.riskIndicator == 'HIGH'
                            ? PdfColors.red900
                            : anomaly.riskIndicator == 'MEDIUM'
                                ? PdfColors.orange900
                                : PdfColors.green900,
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),

            pw.SizedBox(height: 20),
            pw.Text(
              'RECENT TRANSACTION LOGS',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800),
            ),
            pw.SizedBox(height: 8),

            // Transactions Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey200, width: 0.5),
              columnWidths: {
                0: const pw.FlexColumnWidth(2.0),
                1: const pw.FlexColumnWidth(2.0),
                2: const pw.FlexColumnWidth(1.5),
                3: const pw.FlexColumnWidth(1.0),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildPdfTableHeader('Client Name'),
                    _buildPdfTableHeader('Product Segment'),
                    _buildPdfTableHeader('Amount'),
                    _buildPdfTableHeader('Status'),
                  ],
                ),
                ...dataset.transactions.map((txn) {
                  return pw.TableRow(
                    children: [
                      _buildPdfTableCell(txn.clientName),
                      _buildPdfTableCell(txn.category),
                      _buildPdfTableCell(currencyFormat.format(txn.amount)),
                      _buildPdfTableCell(txn.status),
                    ],
                  );
                }).toList(),
              ],
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildPdfKpiCard(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: PdfColors.grey300, width: 1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey600, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 13, color: PdfColor.fromHex('#0055FF'), fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfTableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900),
        textAlign: pw.TextAlign.left,
      ),
    );
  }

  static pw.Widget _buildPdfTableCell(String text, {PdfColor? textColor}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 7, color: textColor ?? PdfColors.grey800),
      ),
    );
  }
}
