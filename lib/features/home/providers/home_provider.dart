import 'package:flutter/material.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';
import 'package:zpendr/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:zpendr/features/goals/data/models/goal_model.dart';
import 'package:zpendr/features/goals/data/repositories/goal_repository.dart';

class HomeProvider extends ChangeNotifier {
  final TransactionRepositoryImpl _txRepo = TransactionRepositoryImpl();
  final GoalRepository _goalRepo = GoalRepository();

  double totalBalance = 0.0;
  double totalInflow = 0.0;
  double totalOutflow = 0.0;
  Map<String, double> categoryBreakdown = {};
  List<TransactionModel> recentTransactions = [];
  List<GoalModel> goals = [];

  HomeProvider() {
    refreshData();
  }

  void refreshData() {
    final transactions = _txRepo.getAll();
    final allGoals = _goalRepo.getAll();

    double inflow = 0;
    double outflow = 0;
    Map<String, double> breakdown = {};

    for (var t in transactions) {
      if (t.isIncome) {
        inflow += t.amount;
      } else {
        outflow += t.amount;
        breakdown[t.category] = (breakdown[t.category] ?? 0) + t.amount;
      }
    }

    totalInflow = inflow;
    totalOutflow = outflow;
    totalBalance = inflow - outflow;
    categoryBreakdown = breakdown;
    recentTransactions = transactions.take(3).toList();
    goals = allGoals;

    notifyListeners();
  }
}
