import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/core/utils/category_utils.dart';
import '../../../../features/transactions/data/models/transaction_model.dart';
import '../../../../features/transactions/data/repositories/transaction_repository_impl.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final _repo = TransactionRepositoryImpl();
  List<TransactionModel> _allTransactions = [];
  List<TransactionModel> _filteredTransactions = [];
  Map<String, double> _categorySpending = {};
  double _totalExpenses = 0;
  DateTime _selectedDate = DateTime.now();

  double _weeklyComparisonPercent = 0;
  bool _isWeeklySpendingUp = false;
  String _mostFrequentCategory = "N/A";
  List<double> _monthlyTotals = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final data = _repo.getAll();
    _allTransactions = data;
    _calculateInsights();
  }

  void _calculateInsights() {
    final now = _selectedDate;
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    _filteredTransactions = _allTransactions.where((t) {
      return t.date.isAfter(
            startOfMonth.subtract(const Duration(seconds: 1)),
          ) &&
          t.date.isBefore(endOfMonth.add(const Duration(seconds: 1)));
    }).toList();

    double total = 0;
    Map<String, double> categories = {};
    Map<String, int> categoryCounts = {};

    for (var t in _filteredTransactions) {
      if (!t.isIncome) {
        total += t.amount;
        categories[t.category] = (categories[t.category] ?? 0) + t.amount;
        categoryCounts[t.category] = (categoryCounts[t.category] ?? 0) + 1;
      }
    }

    if (categoryCounts.isNotEmpty) {
      _mostFrequentCategory = categoryCounts.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
    } else {
      _mostFrequentCategory = "N/A";
    }

    _calculateWeeklyComparison();

    _calculateMonthlyTrend();

    setState(() {
      _totalExpenses = total;
      _categorySpending = categories;
    });
  }

  void _calculateWeeklyComparison() {
    final today = DateTime.now();
    final isCurrentMonth =
        _selectedDate.year == today.year && _selectedDate.month == today.month;

    DateTime referenceDate = isCurrentMonth
        ? today
        : DateTime(_selectedDate.year, _selectedDate.month + 1, 0);

    final startOfThisWeek = referenceDate.subtract(
      Duration(days: referenceDate.weekday - 1),
    );
    final endOfThisWeek = startOfThisWeek.add(
      const Duration(days: 6, hours: 23, minutes: 59),
    );

    final startOfLastWeek = startOfThisWeek.subtract(const Duration(days: 7));
    final endOfLastWeek = startOfThisWeek.subtract(const Duration(seconds: 1));

    double thisWeekTotal = 0;
    double lastWeekTotal = 0;

    for (var t in _allTransactions) {
      if (!t.isIncome) {
        if (t.date.isAfter(
              startOfThisWeek.subtract(const Duration(seconds: 1)),
            ) &&
            t.date.isBefore(endOfThisWeek.add(const Duration(seconds: 1)))) {
          thisWeekTotal += t.amount;
        } else if (t.date.isAfter(
              startOfLastWeek.subtract(const Duration(seconds: 1)),
            ) &&
            t.date.isBefore(endOfLastWeek.add(const Duration(seconds: 1)))) {
          lastWeekTotal += t.amount;
        }
      }
    }

    if (lastWeekTotal == 0) {
      _weeklyComparisonPercent = thisWeekTotal > 0 ? 100 : 0;
      _isWeeklySpendingUp = true;
    } else {
      _weeklyComparisonPercent =
          ((thisWeekTotal - lastWeekTotal) / lastWeekTotal * 100).abs();
      _isWeeklySpendingUp = thisWeekTotal > lastWeekTotal;
    }
  }

  void _calculateMonthlyTrend() {
    List<double> totals = [];
    for (int i = 5; i >= 0; i--) {
      final date = DateTime(_selectedDate.year, _selectedDate.month - i, 1);
      final monthStart = DateTime(date.year, date.month, 1);
      final monthEnd = DateTime(
        date.year,
        date.month + 1,
        1,
      ).subtract(const Duration(seconds: 1));

      double monthTotal = 0;
      for (var t in _allTransactions) {
        if (!t.isIncome &&
            t.date.isAfter(monthStart.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(monthEnd.add(const Duration(seconds: 1)))) {
          monthTotal += t.amount;
        }
      }
      totals.add(monthTotal);
    }
    _monthlyTotals = totals;
  }

  List<BarChartGroupData> _getTrendGroups(BuildContext context) {
    List<BarChartGroupData> groups = [];
    for (int i = 0; i < _monthlyTotals.length; i++) {
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: _monthlyTotals[i],
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              width: 16,
              borderRadius: BorderRadius.circular(4),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 0,
                color: AppColors.ofBorder(context).withOpacity(0.05),
              ),
            ),
          ],
          showingTooltipIndicators: [0],
        ),
      );
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Financial Insights",
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.ofTextPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Analyze your spending patterns",
                      style: TextStyle(
                        color: AppColors.ofTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              sliver: SliverToBoxAdapter(child: _buildMonthPicker()),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSummaryGrid(),
                  const SizedBox(height: 24),
                  _buildTrendChart(),
                  const SizedBox(height: 32),
                  _buildTopCategoryHighlight(),
                  const SizedBox(height: 32),
                  Text(
                    "Spending Categories",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryList(context),
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthPicker() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 12,
        itemBuilder: (context, index) {
          final date = DateTime(
            DateTime.now().year,
            DateTime.now().month - index,
            1,
          );
          final isSelected =
              _selectedDate.year == date.year &&
              _selectedDate.month == date.month;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(DateFormat('MMM yyyy').format(date)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedDate = date;
                    _calculateInsights();
                  });
                }
              },
              selectedColor: AppColors.primary.withOpacity(0.2),
              backgroundColor: Colors.transparent,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.ofTextSecondary(context),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.ofBorder(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return Row(
      children: [
        Expanded(
          child: _buildInsightStat(
            title: "Weekly Status",
            value: "${_weeklyComparisonPercent.toStringAsFixed(0)}%",
            subtitle: _isWeeklySpendingUp
                ? "More than last week"
                : "Less than last week",
            icon: _isWeeklySpendingUp ? Icons.trending_up : Icons.trending_down,
            iconColor: _isWeeklySpendingUp
                ? AppColors.danger
                : AppColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildInsightStat(
            title: "Frequent Type",
            value: _mostFrequentCategory,
            subtitle: "Most transactions here",
            icon: CategoryUtils.getCategoryIcon(_mostFrequentCategory),
            iconColor: AppColors.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildInsightStat({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ofSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ofBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.ofTextSecondary(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.ofTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart() {
    final trendGroups = _getTrendGroups(context);
    final maxTotal = trendGroups.isEmpty
        ? 100.0
        : trendGroups
              .map((g) => g.barRods.first.toY)
              .reduce((a, b) => a > b ? a : b);

    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ofSurface(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.ofBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Monthly Trend",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxTotal == 0 ? 100 : maxTotal * 1.2,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBorderRadius: BorderRadius.circular(8),
                    tooltipPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    tooltipMargin: 8,
                    getTooltipColor: (_) =>
                        AppColors.ofSurfaceElevated(context),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        "₹${rod.toY.toStringAsFixed(0)}",
                        TextStyle(
                          color: AppColors.ofTextPrimary(context),
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= 6)
                          return const SizedBox.shrink();
                        final date = DateTime(
                          _selectedDate.year,
                          _selectedDate.month - (5 - index),
                          1,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            DateFormat('MMM').format(date),
                            style: TextStyle(
                              color: AppColors.ofTextSecondary(context),
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox.shrink();
                        String label = value.toStringAsFixed(0);
                        if (value >= 1000)
                          label = "${(value / 1000).toStringAsFixed(0)}k";
                        return Text(
                          "₹$label",
                          style: TextStyle(
                            color: AppColors.ofTextSecondary(context),
                            fontSize: 9,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: trendGroups.isEmpty || maxTotal == 0
                      ? 100
                      : maxTotal / 3,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.ofBorder(context).withOpacity(0.1),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: trendGroups,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCategoryHighlight() {
    if (_categorySpending.isEmpty) return const SizedBox.shrink();

    final topEntry = _categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCat = topEntry.first;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.ofBalanceCard(context),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flash_on, color: Colors.orange, size: 20),
              const SizedBox(width: 8),
              Text(
                "HIGHEST SPENDING",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            topCat.key,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "₹${topCat.value.toStringAsFixed(0)} spent this month",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context) {
    if (_categorySpending.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Text(
            "No spending data for this month",
            style: TextStyle(color: AppColors.ofTextSecondary(context)),
          ),
        ),
      );
    }

    final sortedEntries = _categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sortedEntries.map((entry) {
        final percentage = (entry.value / _totalExpenses);
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "${(percentage * 100).toStringAsFixed(1)}% of total",
                        style: TextStyle(
                          color: AppColors.ofTextSecondary(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "₹${entry.value.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Stack(
                children: [
                  Container(
                    height: 8,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.ofBorder(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: percentage,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.secondary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
