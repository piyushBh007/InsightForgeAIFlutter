import 'dart:convert';
import 'package:csv/csv.dart';
import '../../data/models/analytics_data.dart';

class DataParser {
  // Parse CSV content bytes
  static List<TransactionRecord> parseCSV(String csvContent) {
    try {
      final List<List<dynamic>> rows = Csv().decode(csvContent);
      if (rows.isEmpty || rows.length < 2) return [];

      // Find headers index
      final headers = rows[0].map((e) => e.toString().trim().toLowerCase()).toList();
      final clientIdx = headers.indexOf('clientname');
      final categoryIdx = headers.indexOf('category');
      final amountIdx = headers.indexOf('amount');
      final statusIdx = headers.indexOf('status');
      final dateIdx = headers.indexOf('timestamp');

      if (clientIdx == -1 || categoryIdx == -1 || amountIdx == -1) {
        throw FormatException('Required columns missing. Expected: ClientName, Category, Amount.');
      }

      final List<TransactionRecord> transactions = [];
      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        if (row.length <= maxOf([clientIdx, categoryIdx, amountIdx])) continue;

        final clientName = row[clientIdx]?.toString() ?? '';
        final category = row[categoryIdx]?.toString() ?? 'Other';
        final amount = double.tryParse(row[amountIdx]?.toString() ?? '0.0') ?? 0.0;
        final status = statusIdx != -1 && row.length > statusIdx ? row[statusIdx]?.toString() ?? 'Completed' : 'Completed';
        
        DateTime timestamp = DateTime.now();
        if (dateIdx != -1 && row.length > dateIdx && row[dateIdx] != null) {
          timestamp = DateTime.tryParse(row[dateIdx].toString()) ?? DateTime.now();
        }

        if (clientName.isNotEmpty && amount > 0.0) {
          transactions.add(TransactionRecord(
            id: 'TXN-IMP-${1000 + transactions.length}',
            timestamp: timestamp,
            clientName: clientName,
            category: category,
            amount: amount,
            status: status,
          ));
        }
      }
      return transactions;
    } catch (e) {
      throw FormatException('Error parsing CSV file: $e');
    }
  }

  // Helper for finding maximum indices
  static int maxOf(List<int> numbers) {
    return numbers.reduce((curr, next) => curr > next ? curr : next);
  }

  // Parse JSON content bytes
  static List<TransactionRecord> parseJSON(String jsonContent) {
    try {
      final decoded = json.decode(jsonContent);
      List<dynamic> list = [];
      if (decoded is List) {
        list = decoded;
      } else if (decoded is Map && decoded.containsKey('transactions')) {
        list = decoded['transactions'];
      } else {
        throw const FormatException('JSON format must be a list of transactions or contain a "transactions" key.');
      }

      final List<TransactionRecord> transactions = [];
      for (var item in list) {
        if (item is Map<String, dynamic>) {
          final clientName = item['clientName'] ?? item['client_name'] ?? '';
          final category = item['category'] ?? 'Other';
          final amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
          final status = item['status'] ?? 'Completed';
          final dateStr = item['timestamp'] ?? item['date'] ?? '';

          if (clientName.isNotEmpty && amount > 0.0) {
            transactions.add(TransactionRecord(
              id: 'TXN-IMP-${1000 + transactions.length}',
              timestamp: DateTime.tryParse(dateStr) ?? DateTime.now(),
              clientName: clientName,
              category: category,
              amount: amount,
              status: status,
            ));
          }
        }
      }
      return transactions;
    } catch (e) {
      throw FormatException('Error parsing JSON file: $e');
    }
  }

  // Generate Sample templates to let the user copy/download
  static String getCSVSampleTemplate() {
    return 'ClientName,Category,Amount,Status,Timestamp\n'
        'Aether Global,SaaS Subscriptions,18250.00,Completed,2026-05-25T14:32:00\n'
        'Voltaic Systems,Enterprise API Access,6400.00,Completed,2026-05-25T16:11:00\n'
        'Nebula Foundry,AI Training Nodes,12800.00,Flagged,2026-05-26T09:12:00\n'
        'Cyberdyne Core,Professional Consulting,4500.00,Pending,2026-05-26T10:04:00';
  }

  static String getJSONSampleTemplate() {
    return json.encode({
      'transactions': [
        {
          'clientName': 'Aether Global',
          'category': 'SaaS Subscriptions',
          'amount': 18250.00,
          'status': 'Completed',
          'timestamp': '2026-05-25T14:32:00'
        },
        {
          'clientName': 'Voltaic Systems',
          'category': 'Enterprise API Access',
          'amount': 6400.00,
          'status': 'Completed',
          'timestamp': '2026-05-25T16:11:00'
        }
      ]
    });
  }
}
