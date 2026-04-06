import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zpendr/core/providers/navigation_provider.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import '../../data/models/goal_model.dart';
import '../../data/repositories/goal_repository.dart';
import '../../../transactions/data/repositories/transaction_repository_impl.dart';

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final _goalRepo = GoalRepository();
  final _txRepo = TransactionRepositoryImpl();
  List<GoalModel> _goals = [];
  int _streakCount = 0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _goals = _goalRepo.getAll();
      _streakCount = _calculateNoSpendStreak();
    });
  }

  int _calculateNoSpendStreak() {
    final allTxs = _txRepo.getAll();
    if (allTxs.isEmpty) return 0;

    final txs = allTxs.where((t) => !t.isIncome).toList();

    DateTime today = DateTime.now();
    DateTime checkDate = DateTime(today.year, today.month, today.day);
    int streak = 0;

    while (true) {
      bool spentThatDay = txs.any(
        (t) =>
            t.date.year == checkDate.year &&
            t.date.month == checkDate.month &&
            t.date.day == checkDate.day,
      );

      if (spentThatDay) break;

      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));

      if (streak >= 365) break;
    }

    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.ofBackground(context),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Wealth Builder",
                          style: TextStyle(
                            color: AppColors.ofTextPrimary(context),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _showAddGoalSheet(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.add, color: Colors.white, size: 16),
                                SizedBox(width: 5),
                                Text(
                                  "Add Goal",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    _buildStreakCard(context, theme),
                    const SizedBox(height: 28),

                    Text(
                      "Savings Goals",
                      style: TextStyle(
                        color: AppColors.ofTextPrimary(context),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            if (_goals.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.ofSurface(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.ofBorder(context),
                          ),
                        ),
                        child: Icon(
                          Icons.track_changes,
                          size: 40,
                          color: AppColors.ofTextSecondary(context),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "No goals yet. Start small!",
                        style: TextStyle(
                          color: AppColors.ofTextSecondary(context),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => GestureDetector(
                      onTap: () => _showGoalOptionsSheet(_goals[index]),
                      child: _buildGoalTile(_goals[index], theme),
                    ),
                    childCount: _goals.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, ThemeData theme) {
    String message;
    if (_streakCount == 0) {
      message = "Start your no-spend streak today!";
    } else if (_streakCount <= 3) {
      message = "Great start! You're building a habit.";
    } else if (_streakCount <= 7) {
      message = "Excellent! You're on fire! 🔥";
    } else {
      message = "Incredible! You're a savings master! 👑";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.ofBalanceCard(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: Colors.white70,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                "NO-SPEND STREAK",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: Colors.white,
                size: 40,
              ),
              const SizedBox(width: 4),
              Text(
                "$_streakCount",
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  "  days",
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalTile(GoalModel goal, ThemeData theme) {
    final progress = (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0);
    final isComplete = progress >= 1.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.ofSurface(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isComplete
                ? AppColors.primary.withOpacity(0.4)
                : AppColors.ofBorder(context),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.ofSurfaceElevated(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(goal.emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.ofTextPrimary(context),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "₹${goal.currentAmount.toInt()} of ₹${goal.targetAmount.toInt()}",
                        style: TextStyle(
                          color: AppColors.ofTextSecondary(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isComplete
                        ? AppColors.primary.withOpacity(0.12)
                        : AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    isComplete
                        ? "🎉 Completed"
                        : "${(progress * 100).toInt()}%",
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: isComplete ? null : () => _showAddMoneyDialog(goal),
                  child: Opacity(
                    opacity: isComplete ? 0.3 : 1.0,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: AppColors.ofBorder(context),
                valueColor: AlwaysStoppedAnimation(
                  isComplete ? Colors.greenAccent : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalOptionsSheet(GoalModel goal) {
    context.read<NavigationProvider>().setNavBarVisibility(false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sc) => Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        decoration: BoxDecoration(
          color: AppColors.ofSurface(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppColors.ofBorder(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              "${goal.emoji} ${goal.title}",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.ofTextPrimary(context),
              ),
            ),
            const SizedBox(height: 24),
            _optionTile(
              context,
              icon: Icons.edit_outlined,
              label: "Edit Goal",
              onTap: () {
                Navigator.pop(sc, 'stay_hidden');
                _showAddGoalSheet(context, goal: goal);
              },
            ),
            _optionTile(
              context,
              icon: Icons.delete_outline,
              label: "Delete Goal",
              color: Colors.red,
              onTap: () {
                _goalRepo.delete(goal.id);
                _refreshData();
                Navigator.pop(sc);
              },
            ),
          ],
        ),
      ),
    ).then((result) {
      if (result != 'stay_hidden' && mounted) {
        context.read<NavigationProvider>().setNavBarVisibility(true);
      }
    });
  }

  Widget _optionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final textCol = color ?? AppColors.ofTextPrimary(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: textCol.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: textCol, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(color: textCol, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }

  void _showAddMoneyDialog(GoalModel goal) {
    final controller = TextEditingController();
    final remaining = goal.targetAmount - goal.currentAmount;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final inputVal = double.tryParse(controller.text) ?? 0;
          final isExceeding = inputVal > remaining;

          return AlertDialog(
            backgroundColor: AppColors.ofSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              "Add to ${goal.title}",
              style: TextStyle(
                color: AppColors.ofTextPrimary(context),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _styledInput(
                  context,
                  controller,
                  "Amount",
                  Icons.add_chart_rounded,
                  isNumber: true,
                  onChanged: (val) => setState(() {}),
                ),
                if (isExceeding)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text(
                      "Max allowed: ₹${remaining.toInt()}",
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            actionsPadding: const EdgeInsets.fromLTRB(0, 0, 20, 20),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "Cancel",
                  style: TextStyle(color: AppColors.ofTextSecondary(context)),
                ),
              ),
              GestureDetector(
                onTap: isExceeding
                    ? null
                    : () {
                        final val = double.tryParse(controller.text) ?? 0;
                        if (val > 0) {
                          goal.currentAmount += val;
                          _goalRepo.update(goal);
                          _refreshData();
                          Navigator.pop(context);
                        }
                      },
                child: Opacity(
                  opacity: isExceeding ? 0.5 : 1.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Add",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddGoalSheet(BuildContext context, {GoalModel? goal}) {
    context.read<NavigationProvider>().setNavBarVisibility(false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddGoalDialog(
        initialGoal: goal,
        onSave: (newGoal) {
          if (goal != null) {
            _goalRepo.update(newGoal);
          } else {
            _goalRepo.add(newGoal);
          }
          _refreshData();
        },
      ),
    ).then((_) => context.read<NavigationProvider>().setNavBarVisibility(true));
  }
}

class _AddGoalDialog extends StatefulWidget {
  final GoalModel? initialGoal;
  final Function(GoalModel) onSave;
  const _AddGoalDialog({required this.onSave, this.initialGoal});

  @override
  State<_AddGoalDialog> createState() => _AddGoalDialogState();
}

class _AddGoalDialogState extends State<_AddGoalDialog> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedEmoji = "🎯";

  @override
  void initState() {
    super.initState();
    if (widget.initialGoal != null) {
      _titleController.text = widget.initialGoal!.title;
      _amountController.text = widget.initialGoal!.targetAmount.toString();
      _selectedEmoji = widget.initialGoal!.emoji;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      decoration: BoxDecoration(
        color: AppColors.ofSurface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.ofBorder(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            "Set New Goal",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.ofTextPrimary(context),
            ),
          ),
          const SizedBox(height: 20),

          _styledInput(
            context,
            _titleController,
            "Goal Name (e.g. New Car)",
            Icons.flag_outlined,
          ),
          const SizedBox(height: 12),

          _styledInput(
            context,
            _amountController,
            "Target Amount",
            Icons.attach_money,
            isNumber: true,
          ),
          const SizedBox(height: 24),

          GestureDetector(
            onTap: () {
              final target = double.tryParse(_amountController.text) ?? 0;
              if (target > 0 && _titleController.text.isNotEmpty) {
                widget.onSave(
                  GoalModel(
                    id:
                        widget.initialGoal?.id ??
                        DateTime.now().millisecondsSinceEpoch.toString(),
                    title: _titleController.text,
                    targetAmount: target,
                    currentAmount: widget.initialGoal?.currentAmount ?? 0.0,
                    emoji: _selectedEmoji,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: Container(
              height: 52,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                "Save Goal",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _styledInput(
  BuildContext context,
  TextEditingController controller,
  String hint,
  IconData icon, {
  bool isNumber = false,
  Function(String)? onChanged,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.ofSurfaceElevated(context),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.ofBorder(context)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: TextField(
      controller: controller,
      onChanged: onChanged,
      textAlignVertical: TextAlignVertical.center,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: AppColors.ofTextPrimary(context), fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.ofTextSecondary(context),
          fontSize: 14,
        ),
        prefixIcon: Icon(
          icon,
          color: AppColors.ofTextSecondary(context),
          size: 18,
        ),
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    ),
  );
}
