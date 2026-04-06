import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/core/widgets/shake_widget.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';
import 'package:zpendr/core/utils/category_utils.dart';

class AddTransactionDialog extends StatefulWidget {
  final Function(TransactionModel) onSave;
  final TransactionModel? initialTransaction;

  const AddTransactionDialog({
    super.key,
    required this.onSave,
    this.initialTransaction,
  });

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  String _amount = "0";
  bool _isIncome = false;
  String _selectedCategory = "Food";
  final TextEditingController _descController = TextEditingController();

  List<Map<String, dynamic>> get _activeCategories => _isIncome
      ? CategoryUtils.incomeCategories
      : CategoryUtils.expenseCategories;

  @override
  void initState() {
    super.initState();
    if (widget.initialTransaction != null) {
      _amount = widget.initialTransaction!.amount.toString();
      _isIncome = widget.initialTransaction!.isIncome;
      _selectedCategory = widget.initialTransaction!.category;
      _descController.text = widget.initialTransaction!.title;
    }
  }

  void _onKeyPress(String value) {
    setState(() {
      if (value == "back") {
        if (_amount.length > 1) {
          _amount = _amount.substring(0, _amount.length - 1);
        } else {
          _amount = "0";
        }
      } else if (value == ".") {
        if (!_amount.contains(".")) _amount += ".";
      } else {
        if (_amount == "0") {
          _amount = value;
        } else {
          _amount += value;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isZero = _amount == "0" || _amount == "0.0";

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: AppColors.ofSurface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.ofBorder(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Row(
              children: [
                Text(
                  "Add Transaction",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ofTextPrimary(context),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.ofSurfaceElevated(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.ofTextSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildToggle(),
            const SizedBox(height: 18),

            ShakeWidget(
              key: _shakeKey,
              child: Text(
                "₹$_amount",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: isZero
                      ? AppColors.danger.withOpacity(0.7)
                      : AppColors.ofTextPrimary(context),
                  letterSpacing: -1,
                ),
              ),
            ),
            const SizedBox(height: 16),

            _buildCategoryGrid(),
            const SizedBox(height: 12),

            Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.ofSurfaceElevated(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.ofBorder(context)),
              ),
              child: TextField(
                controller: _descController,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.ofTextPrimary(context),
                ),
                decoration: InputDecoration(
                  hintText: "Description (optional)",
                  hintStyle: TextStyle(
                    color: AppColors.ofTextSecondary(context),
                    fontSize: 13,
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 14),

            _buildNumpad(),
            const SizedBox(height: 14),

            GestureDetector(
              onTap: () {
                final val = double.tryParse(_amount) ?? 0.0;
                if (val <= 0) {
                  _shakeKey.currentState?.shake();
                  HapticFeedback.heavyImpact();
                  return;
                }
                widget.onSave(
                  TransactionModel(
                    id:
                        widget.initialTransaction?.id ??
                        DateTime.now().millisecondsSinceEpoch.toString(),
                    title: _descController.text.isEmpty
                        ? _selectedCategory
                        : _descController.text,
                    amount: val,
                    isIncome: _isIncome,
                    category: _selectedCategory,
                    date: widget.initialTransaction?.date ?? DateTime.now(),
                  ),
                );
                Navigator.pop(context);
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
                  "Save Transaction",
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
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.ofSurfaceElevated(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.ofBorder(context)),
      ),
      child: Row(
        children: [
          _toggleBtn("Expense", !_isIncome),
          _toggleBtn("Income", _isIncome),
        ],
      ),
    );
  }

  Widget _toggleBtn(String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _isIncome = label == "Income";
          _selectedCategory = _activeCategories.first['name'];
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : AppColors.ofTextSecondary(context),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.05,
      ),
      itemCount: _activeCategories.length,
      itemBuilder: (context, index) {
        final cat = _activeCategories[index];
        final isSelected = _selectedCategory == cat['name'];
        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = cat['name']),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.15)
                  : AppColors.ofSurfaceElevated(context),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.ofBorder(context),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(cat['emoji'], style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  cat['name'],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.ofTextSecondary(context),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNumpad() {
    final keys = [
      ["1", "2", "3"],
      ["4", "5", "6"],
      ["7", "8", "9"],
      [".", "0", "back"],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          children: row.map((key) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: GestureDetector(
                  onTap: () => _onKeyPress(key),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.ofSurfaceElevated(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.ofBorder(context)),
                    ),
                    alignment: Alignment.center,
                    child: key == "back"
                        ? Icon(
                            Icons.backspace_outlined,
                            color: AppColors.ofTextSecondary(context),
                            size: 20,
                          )
                        : Text(
                            key,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ofTextPrimary(context),
                            ),
                          ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
