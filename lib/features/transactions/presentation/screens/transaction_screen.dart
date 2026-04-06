import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zpendr/core/providers/navigation_provider.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/core/widgets/transaction_tile.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';
import 'package:zpendr/features/transactions/presentation/widgets/add_transaction_dialog.dart';
import 'package:zpendr/features/transactions/providers/transaction_provider.dart';
import 'package:zpendr/features/home/providers/home_provider.dart';
import 'package:zpendr/features/transactions/data/repositories/transaction_repository_impl.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onFocusChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TransactionProvider>().setFilter('All');
      }
    });
  }

  @override
  void dispose() {
    _searchFocus.removeListener(_onFocusChange);
    _searchFocus.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_searchFocus.hasFocus) {
      final provider = context.read<TransactionProvider>();
      if (provider.isSearching && provider.searchQuery.isEmpty) {
        provider.setSearchState(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final provider = context.watch<TransactionProvider>();
    final groupedData = provider.getGroupedTransactions();

    return Scaffold(
      backgroundColor: AppColors.ofBackground(context),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.ofBackground(context),
              padding: const EdgeInsets.fromLTRB(0, 20, 0, 16),
              child: _buildHeader(context, theme, colors, provider),
            ),

            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: _buildBalanceSection(theme, provider.totalBalance),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.ofSurface(context),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 36,
                            height: 4,
                            margin: const EdgeInsets.only(top: 12),
                            decoration: BoxDecoration(
                              color: AppColors.ofBorder(context),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 14, 16, 6),
                            child: Row(
                              children: [
                                Text(
                                  "History",
                                  style: TextStyle(
                                    color: AppColors.ofTextPrimary(context),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                _FilterPill(
                                  currentFilter: provider.selectedFilter,
                                  onFilterChanged: (value) =>
                                      provider.setFilter(value),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (groupedData.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Container(
                        color: AppColors.ofSurface(context),
                        padding: const EdgeInsets.only(
                          top: 60,
                          bottom: 80,
                          left: 20,
                          right: 20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.history_toggle_off,
                              size: 64,
                              color: AppColors.ofBorder(context),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No history yet.",
                              style: TextStyle(
                                color: AppColors.ofTextSecondary(context),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final date = groupedData.keys.elementAt(index);
                        final items = groupedData[date]!;
                        return Container(
                          color: AppColors.ofSurface(context),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                child: Text(
                                  date,
                                  style: TextStyle(
                                    color: AppColors.ofTextSecondary(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              ...items.map(
                                (t) => TransactionTile(
                                  transaction: t,
                                  onDelete: () {
                                    final repo = TransactionRepositoryImpl();
                                    repo.delete(t.id);
                                    provider.refreshData();
                                    if (context.mounted) {
                                      context
                                          .read<HomeProvider>()
                                          .refreshData();
                                    }
                                  },
                                  onEdit: () {
                                    _showAddTransactionSheet(
                                      context,
                                      provider,
                                      transaction: t,
                                    );
                                  },
                                ),
                              ),
                              if (index == groupedData.length - 1)
                                const SizedBox(height: 120),
                            ],
                          ),
                        );
                      }, childCount: groupedData.length),
                    ),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Container(color: AppColors.ofSurface(context)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: GestureDetector(
          onTap: () => _showAddTransactionSheet(context, provider),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 24),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    TransactionProvider provider,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 48,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: provider.isSearching
              ? Container(
                  key: const ValueKey('search_pill'),
                  decoration: BoxDecoration(
                    color: AppColors.ofSurfaceElevated(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.ofBorder(context)),
                  ),
                  child: TextField(
                    focusNode: _searchFocus,
                    autofocus: true,
                    style: TextStyle(color: AppColors.ofTextPrimary(context)),
                    textAlignVertical: TextAlignVertical.center,
                    decoration: InputDecoration(
                      hintText: "Search transactions...",
                      hintStyle: TextStyle(
                        color: AppColors.ofTextSecondary(context),
                      ),
                      border: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.search,
                        size: 18,
                        color: AppColors.ofTextSecondary(context),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.ofTextSecondary(context),
                        ),
                        onPressed: () {
                          provider.setSearchState(false);
                        },
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (value) => provider.setSearchQuery(value),
                  ),
                )
              : Row(
                  key: const ValueKey('user_header'),
                  children: [
                    Text(
                      "Transactions",
                      style: TextStyle(
                        color: AppColors.ofTextPrimary(context),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        provider.setSearchState(true);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.ofSurfaceElevated(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.ofBorder(context),
                          ),
                        ),
                        child: Icon(
                          Icons.search,
                          size: 18,
                          color: AppColors.ofTextSecondary(context),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildBalanceSection(ThemeData theme, double balance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        gradient: AppGradients.ofBalanceCard(context),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.10),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Total Balance",
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${balance < 0 ? '- ' : ''}₹${balance.abs().toStringAsFixed(2)}",
            style: theme.textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 40,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTransactionSheet(
    BuildContext context,
    TransactionProvider provider, {
    TransactionModel? transaction,
  }) {
    context.read<NavigationProvider>().setNavBarVisibility(false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionDialog(
        initialTransaction: transaction,
        onSave: (tx) {
          if (transaction != null) {
            provider.updateTransaction(tx);
          } else {
            provider.addTransaction(tx);
          }
          provider.setSearchState(false);
          if (context.mounted) {
            context.read<HomeProvider>().refreshData();
          }
        },
      ),
    ).then((_) {
      if (context.mounted) {
        context.read<NavigationProvider>().setNavBarVisibility(true);
      }
    });
  }
}

class _FilterPill extends StatefulWidget {
  final String currentFilter;
  final Function(String) onFilterChanged;

  const _FilterPill({
    required this.currentFilter,
    required this.onFilterChanged,
  });

  @override
  State<_FilterPill> createState() => _FilterPillState();
}

class _FilterPillState extends State<_FilterPill> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      onTapOutside: (event) => setState(() => _isExpanded = false),
      child: GestureDetector(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.ofSurfaceElevated(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.ofBorder(context)),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 14,
                  color: AppColors.ofTextSecondary(context),
                ),
                const SizedBox(width: 8),
                if (!_isExpanded)
                  Text(
                    widget.currentFilter,
                    key: ValueKey(widget.currentFilter),
                    style: TextStyle(
                      color: AppColors.ofTextSecondary(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Row(
                    key: const ValueKey('expanded_options'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _filterOption("All"),
                      _divider(),
                      _filterOption("Income"),
                      _divider(),
                      _filterOption("Expense"),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _divider() => Container(
    height: 12,
    width: 1,
    margin: const EdgeInsets.symmetric(horizontal: 10),
    color: AppColors.ofBorder(context),
  );

  Widget _filterOption(String label) {
    final isSelected = widget.currentFilter == label;
    return GestureDetector(
      onTap: () {
        widget.onFilterChanged(label);
        setState(() => _isExpanded = false);
      },
      child: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? AppColors.primary
              : AppColors.ofTextSecondary(context),
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    );
  }
}
