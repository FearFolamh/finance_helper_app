import 'package:flutter/material.dart';
import '../models/transaction.dart';
import 'add_transaction_screen.dart'; // для редактирования

class TransactionDetailScreen extends StatelessWidget {
  final Transaction transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали операции'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddTransactionScreen(transaction: transaction),
                ),
              );
                if (context.mounted) Navigator.pop(context); // обновить предыдущий экран
                
            }
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                leading: Icon(
                  isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isIncome ? Colors.green : Colors.red,
                  size: 40,
                ),
                title: Text(
                  transaction.category,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(transaction.comment.isEmpty ? 'Без комментария' : transaction.comment),
                trailing: Text(
                  '${isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)} ₽',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Дата: ${transaction.date.day}.${transaction.date.month}.${transaction.date.year}'),
            const SizedBox(height: 10),
            Text('Тип: ${isIncome ? 'Доход' : 'Расход'}'),
          ],
        ),
      ),
    );
  }
}