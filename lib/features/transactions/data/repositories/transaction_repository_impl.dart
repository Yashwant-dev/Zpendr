import 'package:hive/hive.dart';
import 'package:zpendr/features/transactions/data/domain/repositories/transaction_repository.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  Box<TransactionModel> get _box => Hive.box<TransactionModel>('transactions');

  @override
  List<TransactionModel> getAll() {
    final items = _box.values.toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  @override
  Future<void> add(TransactionModel t) => _box.put(t.id, t);

  @override
  Future<void> update(TransactionModel t) => _box.put(t.id, t);

  @override
  Future<void> delete(String id) => _box.delete(id);
}
