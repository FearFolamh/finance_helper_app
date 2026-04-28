import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/transaction.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => StatisticsScreenState();   // ← Публичный
}

class StatisticsScreenState extends State<StatisticsScreen> {        // ← Публичный класс!
  List<Transaction> _transactions = [];
  bool _isLoading = true;

  // Публичный метод для обновления из MainScreen
  Future<void> loadData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('transactions');

    if (data != null) {
      final List<dynamic> list = jsonDecode(data);
      _transactions = list.map((e) => Transaction.fromJson(e)).toList();
    }

    setState(() => _isLoading = false);
  }

  Map<String, double> get expensesByCategory {
    final map = <String, double>{};
    for (var tx in _transactions) {
      if (tx.type == 'expense') {
        map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  double get totalIncome => _transactions
      .where((t) => t.type == 'income')
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == 'expense')
      .fold(0.0, (sum, t) => sum + t.amount);

  @override
  Widget build(BuildContext context) {
    final expenses = expensesByCategory;

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: loadData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Баланс
                  Card(
                    color: const Color(0xFF1E1E1E),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('Общий баланс', style: TextStyle(fontSize: 18)),
                          Text(
                            '${(totalIncome - totalExpense).toStringAsFixed(0)} ₽',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: (totalIncome - totalExpense) >= 0 ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Доходы и расходы
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          color: const Color(0xFF1E1E1E),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                const Text('Доходы', style: TextStyle(color: Colors.green)),
                                Text('+${totalIncome.toStringAsFixed(0)} ₽',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          color: const Color(0xFF1E1E1E),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                const Text('Расходы', style: TextStyle(color: Colors.red)),
                                Text('-${totalExpense.toStringAsFixed(0)} ₽',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  const Text('Расходы по категориям', 
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),

                  SizedBox(
                    height: 280,
                    child: expenses.isEmpty
                        ? const Center(child: Text('Пока нет расходов', style: TextStyle(fontSize: 16)))
                        : PieChart(
                            PieChartData(
                              sectionsSpace: 4,
                              centerSpaceRadius: 50,
                              sections: expenses.entries.map((entry) {
                                final color = Colors.primaries[entry.key.hashCode % Colors.primaries.length];
                                return PieChartSectionData(
                                  value: entry.value,
                                  title: '${entry.value.toStringAsFixed(0)}₽',
                                  color: color,
                                  radius: 100,
                                  titleStyle: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                  ),

                  const SizedBox(height: 20),
                  ...expenses.entries.map((e) => ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.primaries[e.key.hashCode % Colors.primaries.length],
                        ),
                        title: Text(e.key),
                        trailing: Text('${e.value.toStringAsFixed(0)} ₽'),
                      )),
                ],
              ),
            ),
          );
  }
}