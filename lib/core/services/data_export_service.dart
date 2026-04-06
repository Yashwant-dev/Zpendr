import 'dart:io' show File;
import 'package:url_launcher/url_launcher.dart';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';

class DataExportService {
  static Future<void> exportTransactionsToCsv() async {
    try {
      final box = Hive.box<TransactionModel>('transactions');
      final transactions = box.values.toList();

      if (transactions.isEmpty) {
        throw Exception('No transactions found to export.');
      }
      List<List<dynamic>> rows = [];

      rows.add(['Date', 'Time', 'Title', 'Amount', 'Category', 'Type', 'ID']);

      for (var tx in transactions) {
        rows.add([
          DateFormat('dd-MM-yyyy').format(tx.date),
          DateFormat('HH:mm').format(tx.date),
          tx.title,
          tx.amount,
          tx.category,
          tx.isIncome ? 'Income' : 'Expense',
          tx.id,
        ]);
      }

      String csvData = const ListToCsvConverter().convert(rows);

      if (kIsWeb) {
        final String csvBase64 = Uri.encodeComponent(csvData);
        final Uri uri = Uri.parse('data:text/csv;charset=utf-8,$csvBase64');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        } else {
          throw Exception('Could not trigger download in browser.');
        }
      } else {
        final directory = await getTemporaryDirectory();
        final String path =
            '${directory.path}/zpendr_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
        final File file = File(path);
        await file.writeAsString(csvData);
        await Share.shareXFiles([
          XFile(path),
        ], subject: 'Zpendr Transaction Export');
      }
    } catch (e) {
      rethrow;
    }
  }
}
