import 'package:flutter/material.dart';
import '../models/expense.dart';

class ExpenseInput extends StatelessWidget {
  final Function(Expense) onAdd;

  ExpenseInput({super.key, required this.onAdd});

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  void submit() {
    final amount = double.tryParse(amountController.text);
    if (titleController.text.isEmpty || amount == null) return;

    onAdd(Expense(
      title: titleController.text,
      amount: amount,
    ));

    titleController.clear();
    amountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: titleController,
          decoration: const InputDecoration(labelText: "Expense Title"),
        ),
        TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "Amount"),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: submit,
          child: const Text("Add Expense"),
        ),
      ],
    );
  }
}
