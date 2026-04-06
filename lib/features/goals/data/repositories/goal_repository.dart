import 'package:hive/hive.dart';
import '../models/goal_model.dart';

class GoalRepository {
  Box<GoalModel> get _box => Hive.box<GoalModel>('goals');

  List<GoalModel> getAll() => _box.values.toList();
  Future<void> add(GoalModel goal) => _box.put(goal.id, goal);
  Future<void> update(GoalModel goal) => _box.put(goal.id, goal);
  Future<void> delete(String id) => _box.delete(id);
}