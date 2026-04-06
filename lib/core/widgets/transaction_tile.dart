import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zpendr/core/utils/category_utils.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';
import 'package:provider/provider.dart';
import 'package:zpendr/core/providers/navigation_provider.dart';
import 'package:zpendr/features/transactions/presentation/screens/transaction_detail_screen.dart';
import 'package:zpendr/features/transactions/data/repositories/transaction_repository_impl.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTapOverride;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onEdit,
    this.onDelete,
    this.onTapOverride,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final amountColor = isIncome ? AppColors.primary : AppColors.danger;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.ofSurfaceElevated(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ofBorder(context), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTapOverride ?? () => _showTransactionDetail(context),
          borderRadius: BorderRadius.circular(18),
          splashColor: AppColors.primary.withOpacity(0.06),
          highlightColor: AppColors.primary.withOpacity(0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: amountColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    CategoryUtils.getCategoryIcon(transaction.category),
                    size: 22,
                    color: amountColor,
                  ),
                ),
                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.category,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.ofTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        transaction.title,
                        style: TextStyle(
                          color: AppColors.ofTextSecondary(context),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${isIncome ? '+' : '-'}₹${transaction.amount.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: amountColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('hh:mm a').format(transaction.date),
                      style: TextStyle(
                        color: AppColors.ofTextSecondary(context),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTransactionDetail(BuildContext context) {
    context.read<NavigationProvider>().setNavBarVisibility(false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TransactionDetail(
        transaction: transaction,
        onDelete:
            onDelete ??
            () {
              final repo = TransactionRepositoryImpl();
              repo.delete(transaction.id);
              Navigator.pop(context);
            },
        onEdit:
            onEdit ??
            () {
              Navigator.pop(context);
            },
      ),
    ).then((_) => context.read<NavigationProvider>().setNavBarVisibility(true));
  }
}
