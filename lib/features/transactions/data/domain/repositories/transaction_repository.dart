import 'package:zpendr/features/transactions/data/models/transaction_model.dart';

abstract class TransactionRepository {
  List<TransactionModel> getAll();
  Future<void> add(TransactionModel t);
  Future<void> update(TransactionModel t);
  Future<void> delete(String id);
}
