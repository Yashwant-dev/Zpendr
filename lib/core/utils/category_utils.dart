import 'package:flutter/material.dart';

class CategoryUtils {
  static IconData getCategoryIcon(String cat) {
    switch (cat) {
      case 'Food':
        return Icons.restaurant;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Transport':
        return Icons.directions_car;
      case 'Bills':
        return Icons.receipt_long;
      case 'Health':
        return Icons.medical_services;
      case 'Fun':
        return Icons.sports_esports;
      case 'Subscriptions':
        return Icons.subscriptions;
      case 'Salary':
        return Icons.work;
      case 'Side Income':
        return Icons.laptop;
      case 'Business':
        return Icons.business_center;
      case 'Investment':
        return Icons.trending_up;
      case 'Interest':
        return Icons.percent;
      case 'Gift / Pocket Money':
        return Icons.card_giftcard;
      case 'Refund / Cashback':
        return Icons.replay;

      case '📦 Other':
        return Icons.category;
      default:
        return Icons.receipt;
    }
  }

  static final List<Map<String, dynamic>> expenseCategories = [
    {'name': 'Food', 'emoji': '🍔'},
    {'name': 'Shopping', 'emoji': '🛒'},
    {'name': 'Transport', 'emoji': '🚗'},
    {'name': 'Bills', 'emoji': '🏠'},
    {'name': 'Health', 'emoji': '💊'},
    {'name': 'Fun', 'emoji': '🎮'},
    {'name': 'Subscriptions', 'emoji': '📱'},
    {'name': 'Other', 'emoji': '📦'},
  ];

  static final List<Map<String, dynamic>> incomeCategories = [
    {'name': 'Salary', 'emoji': '💼'},
    {'name': 'Side Income', 'emoji': '💻'},
    {'name': 'Business', 'emoji': '🧑‍💼'},
    {'name': 'Investment', 'emoji': '📈'},
    {'name': 'Interest', 'emoji': '💸'},
    {'name': 'Gift', 'emoji': '🎁'},
    {'name': 'Refund', 'emoji': '🔁'},
    {'name': 'Other', 'emoji': '📦'},
  ];
}
