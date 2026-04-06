import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';
import 'package:zpendr/features/transactions/data/repositories/transaction_repository_impl.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepositoryImpl _repo = TransactionRepositoryImpl();

  List<TransactionModel> _transactions = [];
  double _totalBalance = 0.0;
  String _selectedFilter = 'All';
  bool _isSearching = false;
  String _searchQuery = "";

  List<TransactionModel> get transactions => _transactions;
  double get totalBalance => _totalBalance;
  String get selectedFilter => _selectedFilter;
  bool get isSearching => _isSearching;
  String get searchQuery => _searchQuery;

  TransactionProvider() {
    refreshData();
  }

  void refreshData() {
    final data = _repo.getAll();
    double balance = 0;
    for (var t in data) {
      balance += t.isIncome ? t.amount : -t.amount;
    }
    _transactions = data;
    _totalBalance = balance;
    notifyListeners();
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void setSearchState(bool isSearching) {
    _isSearching = isSearching;
    if (!isSearching) _searchQuery = "";
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void deleteTransaction(String id) {
    _repo.delete(id);
    refreshData();
  }

  void addTransaction(TransactionModel tx) {
    _repo.add(tx);
    refreshData();
  }

  void updateTransaction(TransactionModel tx) {
    _repo.update(tx);
    refreshData();
  }

  Map<String, List<TransactionModel>> getGroupedTransactions() {
    Map<String, List<TransactionModel>> grouped = {};
    final query = _searchQuery.toLowerCase();

    for (var t in _transactions) {
      if (query.isNotEmpty) {
        final matchesTitle = t.title.toLowerCase().contains(query);
        final matchesCategory = t.category.toLowerCase().contains(query);
        if (!matchesTitle && !matchesCategory) continue;
      }
      if (_selectedFilter == 'Income' && !t.isIncome) continue;
      if (_selectedFilter == 'Expense' && t.isIncome) continue;

      String dateKey = _getFriendlyDate(t.date);
      grouped.putIfAbsent(dateKey, () => []).add(t);
    }

    return grouped;
  }

  String _getFriendlyDate(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day &&
        date.month == now.month &&
        date.year == now.year) {
      return "TODAY";
    }
    return DateFormat('d MMMM').format(date).toUpperCase();
  }
}
