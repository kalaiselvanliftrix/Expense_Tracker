import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/expense.dart';

class StorageService {
  static const String _budgetKey = 'total_budget';
  static const String _expensesKey = 'expenses';

  // ✅ REQUIRED DEFAULT CONSTRUCTOR
  StorageService();

  Future<void> saveBudget(double budget) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_budgetKey, budget);
  }

  Future<double> loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_budgetKey) ?? 0;
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
    jsonEncode(expenses.map((e) => e.toJson()).toList());
    await prefs.setString(_expensesKey, encoded);
  }

  Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_expensesKey);
    if (data == null) return [];

    final List decoded = jsonDecode(data);
    return decoded.map((e) => Expense.fromJson(e)).toList();
  }
}
