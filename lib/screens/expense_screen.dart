import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';
import '../widgets/expense_input.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final StorageService storage = StorageService();

  double totalBudget = 0;
  double balance = 0;
  bool thresholdAlertShown = false;

  List<Expense> expenses = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  double get totalExpenses =>
      expenses.fold(0, (sum, e) => sum + e.amount);

  Future<void> loadData() async {
    totalBudget = await storage.loadBudget();
    expenses = await storage.loadExpenses();
    setState(() => balance = totalBudget - totalExpenses);
  }

  void updateBudget(String value) async {
    final newBudget = double.tryParse(value);
    if (newBudget == null) return;

    setState(() {
      totalBudget = newBudget;
      balance = totalBudget - totalExpenses;
      thresholdAlertShown = false;
    });

    await storage.saveBudget(totalBudget);
  }

  void addExpense(Expense expense) async {
    setState(() {
      expenses.add(expense);
      balance = totalBudget - totalExpenses;
    });

    await storage.saveExpenses(expenses);
    checkAlerts();
  }

  void editExpense(int index, Expense updated) async {
    setState(() {
      expenses[index] = updated;
      balance = totalBudget - totalExpenses;
    });

    await storage.saveExpenses(expenses);
    checkAlerts();
  }

  void deleteExpense(int index) async {
    setState(() {
      expenses.removeAt(index);
      balance = totalBudget - totalExpenses;
    });

    await storage.saveExpenses(expenses);
  }

  void checkAlerts() {
    if (balance < 0) {
      showDialogMessage("Budget Exceeded", "You exceeded your budget.");
    } else if (!thresholdAlertShown &&
        balance <= totalBudget * 0.2) {
      thresholdAlertShown = true;
      showDialogMessage(
        "Low Balance",
        "Only 20% of your budget is remaining.",
      );
    }
  }

  void showDialogMessage(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  void showEditDialog(int index) {
    final titleController =
    TextEditingController(text: expenses[index].title);
    final amountController =
    TextEditingController(text: expenses[index].amount.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final amount =
              double.tryParse(amountController.text);
              if (amount == null) return;

              editExpense(
                index,
                Expense(
                  title: titleController.text,
                  amount: amount,
                ),
              );
              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Expense Tracker")),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                keyboardType: TextInputType.number,
                decoration:
                const InputDecoration(labelText: "Total Budget"),
                onSubmitted: updateBudget,
              ),

              const SizedBox(height: 12),

              Text("Total Budget: \$${totalBudget.toStringAsFixed(2)}"),
              const SizedBox(height: 4),
              Text(
                "Balance: \$${balance.toStringAsFixed(2)}",
                style: TextStyle(
                  color: balance < 0 ? Colors.red : Colors.green,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Divider(),

              ExpenseInput(onAdd: addExpense),

              const Divider(),

              Expanded(
                child: ListView.builder(
                  itemCount: expenses.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(expenses[i].title),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("\$${expenses[i].amount}"),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => showEditDialog(i),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => deleteExpense(i),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
