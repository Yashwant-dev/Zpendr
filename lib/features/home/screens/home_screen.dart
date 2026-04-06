import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:zpendr/core/providers/navigation_provider.dart';
import 'package:zpendr/core/providers/theme_provider.dart';
import 'package:zpendr/core/widgets/transaction_tile.dart';
import 'package:zpendr/features/home/providers/home_provider.dart';
import 'package:zpendr/features/transactions/providers/transaction_provider.dart';
import 'package:zpendr/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/core/services/data_export_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final provider = context.watch<HomeProvider>();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.ofSurface(context),
          onRefresh: () async => provider.refreshData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildHeader(context, theme, colors),
                const SizedBox(height: 20),
                _buildQuickInsights(context, provider),
                const SizedBox(height: 24),
                _buildMainBalanceCard(
                  context,
                  theme,
                  colors,
                  provider.totalBalance,
                ),
                const SizedBox(height: 16),
                _buildInflowOutflowRow(context, colors, provider),
                const SizedBox(height: 32),
                _buildSectionHeader(context, theme, "Spending Breakdown", null),
                const SizedBox(height: 14),
                _buildSpendingVisualizer(context, colors, provider),
                const SizedBox(height: 32),
                _buildSectionHeader(
                  context,
                  theme,
                  "Savings Progress",
                  "/goals",
                ),
                const SizedBox(height: 14),
                _buildGoalPreview(context, colors, theme, provider),
                const SizedBox(height: 32),
                _buildSectionHeader(
                  context,
                  theme,
                  "Recent Activity",
                  "/transactions",
                ),
                const SizedBox(height: 14),
                _buildRecentList(context, colors, theme, provider),
                const SizedBox(height: 110),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final box = Hive.box('settings');
    final String userName = box.get('userName', defaultValue: 'User');
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hey, $userName!",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.ofTextPrimary(context),
                ),
              ),
              Text(
                "Your finances, at a glance",
                style: TextStyle(
                  color: AppColors.ofTextSecondary(context),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => _showSettingsBottomSheet(context, userName),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.ofSurfaceElevated(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.ofBorder(context)),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.settings_outlined,
              size: 18,
              color: AppColors.ofTextSecondary(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickInsights(BuildContext context, HomeProvider provider) {
    final topCategory = provider.categoryBreakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final mainCategory = topCategory.isNotEmpty
        ? topCategory.first.key
        : "Spending";

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _insightChip(
            context,
            "Today's Spend",
            "₹${provider.totalOutflow.toStringAsFixed(0)}",
            Icons.shopping_bag_outlined,
            AppColors.orange,
          ),
          const SizedBox(width: 12),
          _insightChip(
            context,
            "Top Category",
            mainCategory,
            Icons.pie_chart_outline_rounded,
            AppColors.primary,
          ),
          const SizedBox(width: 12),
          _insightChip(
            context,
            "Total Inflow",
            "₹${provider.totalInflow.toStringAsFixed(0)}",
            Icons.trending_up_rounded,
            AppColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _insightChip(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color accentColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.ofSurfaceElevated(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ofBorder(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: accentColor),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.ofTextSecondary(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.ofTextPrimary(context),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSettingsBottomSheet(BuildContext context, String userName) async {
    final navProvider = context.read<NavigationProvider>();
    navProvider.setNavBarVisibility(false);

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final themeProvider = context.watch<ThemeProvider>();
        final theme = Theme.of(context);

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.ofSurface(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 28),
                  decoration: BoxDecoration(
                    color: AppColors.ofBorder(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  userName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                _settingsTile(
                  context,
                  icon: themeProvider.isDarkMode
                      ? Icons.dark_mode
                      : Icons.light_mode,
                  iconColor: AppColors.primary,
                  title: "Dark Mode",
                  trailing: Switch.adaptive(
                    value: themeProvider.isDarkMode,
                    activeColor: AppColors.primary,
                    onChanged: (value) => themeProvider.toggleTheme(),
                  ),
                ),
                const SizedBox(height: 8),
                _settingsTile(
                  context,
                  icon: Icons.download,
                  iconColor: AppColors.secondary,
                  title: "Data Export",
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.ofTextSecondary(context),
                  ),
                  onTap: () async {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Preparing your export..."),
                        duration: Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );

                    try {
                      await DataExportService.exportTransactionsToCsv();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Export failed: ${e.toString()}"),
                            backgroundColor: AppColors.danger,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );

    if (context.mounted) {
      navProvider.setNavBarVisibility(true);
    }
  }

  Widget _settingsTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.ofSurfaceElevated(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.ofBorder(context)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildMainBalanceCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    double balance,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.ofBalanceCard(context),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Total Balance",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  _cardChip(const Color(0xFF8B5CF6)),
                  const SizedBox(width: 4),
                  _cardChip(const Color(0xFF3B82F6)),
                  const SizedBox(width: 4),
                  _cardChip(AppColors.ofPrimary(context)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            "${balance < 0 ? '- ' : ''}₹${balance.abs().toStringAsFixed(2)}",
            style: theme.textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 40,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  balance > 0
                      ? Icons.bolt
                      : balance == 0
                      ? Icons.info_outline
                      : Icons.warning_amber_rounded,
                  size: 13,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
                Text(
                  balance > 0
                      ? "Safe to spend"
                      : balance == 0
                      ? "No funds available"
                      : "Over budget",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardChip(Color color) {
    return Container(
      width: 24,
      height: 14,
      decoration: BoxDecoration(
        color: color.withOpacity(0.7),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildInflowOutflowRow(
    BuildContext context,
    ColorScheme colors,
    HomeProvider provider,
  ) {
    return Row(
      children: [
        Expanded(
          child: _miniStatCard(
            context,
            "Inflow",
            provider.totalInflow,
            Icons.south_west_rounded,
            AppColors.ofPrimary(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _miniStatCard(
            context,
            "Outflow",
            provider.totalOutflow,
            Icons.north_east_rounded,
            AppColors.ofDanger(context),
          ),
        ),
      ],
    );
  }

  Widget _miniStatCard(
    BuildContext context,
    String label,
    double val,
    IconData icon,
    Color accent,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.ofSurface(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.ofBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 16),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              color: AppColors.ofTextSecondary(context),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "₹${val.toInt()}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: AppColors.ofTextPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingVisualizer(
    BuildContext context,
    ColorScheme colors,
    HomeProvider provider,
  ) {
    if (provider.totalOutflow == 0 || provider.categoryBreakdown.isEmpty) {
      return Text(
        "No spending data yet.",
        style: TextStyle(color: AppColors.ofTextSecondary(context)),
      );
    }

    final sortedCategories = provider.categoryBreakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topCategories = sortedCategories.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 10,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.ofBorder(context),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: sortedCategories.map((entry) {
              final percentage = entry.value / provider.totalOutflow;
              return Expanded(
                flex: (percentage * 100).round().clamp(1, 100),
                child: Container(color: _getCategoryColor(context, entry.key)),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: topCategories.map((entry) {
            return _legendDot(
              context,
              _getCategoryColor(context, entry.key),
              entry.key,
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getCategoryColor(BuildContext context, String category) {
    switch (category) {
      case 'Food':
        return AppColors.ofPrimary(context);
      case 'Transport':
        return AppColors.ofSecondary(context);
      case 'Shopping':
        return AppColors.ofOrange(context);
      case 'Bills':
        return AppColors.ofWarning(context);
      case 'Health':
        return Colors.teal;
      case 'Fun':
        return Colors.pinkAccent;
      case 'Subscriptions':
        return Colors.indigoAccent;
      default:
        return AppColors.ofDanger(context);
    }
  }

  Widget _legendDot(BuildContext context, Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: AppColors.ofTextSecondary(context),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildGoalPreview(
    BuildContext context,
    ColorScheme colors,
    ThemeData theme,
    HomeProvider provider,
  ) {
    if (provider.goals.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.ofSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.ofBorder(context)),
        ),
        child: Center(
          child: Text(
            "Set a goal to start saving! 🎯",
            style: TextStyle(color: AppColors.ofTextSecondary(context)),
          ),
        ),
      );
    }

    final goal = provider.goals.first;
    final progress = (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ofSurface(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.ofBorder(context)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(goal.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.ofTextPrimary(context),
                      ),
                    ),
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
                  color: AppColors.ofPrimary(context).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${(progress * 100).toInt()}%",
                  style: TextStyle(
                    color: AppColors.ofPrimary(context),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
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
              backgroundColor: AppColors.ofBorder(context),
              valueColor: AlwaysStoppedAnimation(AppColors.ofPrimary(context)),
              minHeight: 7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentList(
    BuildContext context,
    ColorScheme colors,
    ThemeData theme,
    HomeProvider provider,
  ) {
    if (provider.recentTransactions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            "No recent activity.",
            style: TextStyle(color: AppColors.ofTextSecondary(context)),
          ),
        ),
      );
    }

    return Column(
      children: provider.recentTransactions
          .map(
            (tx) => TransactionTile(
              transaction: tx,
              onDelete: () {
                final repo = TransactionRepositoryImpl();
                repo.delete(tx.id);
                provider.refreshData();
                if (context.mounted) {
                  Navigator.pop(context);
                  context.read<TransactionProvider>().refreshData();
                }
              },
            ),
          )
          .toList(),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    ThemeData theme,
    String title,
    String? route,
  ) {
    return GestureDetector(
      onTap: route != null ? () => context.go(route) : null,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.ofTextPrimary(context),
            ),
          ),
          if (route != null)
            Row(
              children: [
                const Text(
                  "See all",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 11,
                  color: AppColors.primary,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
