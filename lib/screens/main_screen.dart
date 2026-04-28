import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'transactions_screen.dart';
import 'statistics_screen.dart';
import 'currency_screen.dart';
import 'add_transaction_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final GlobalKey<TransactionsScreenState> _transactionsKey = GlobalKey<TransactionsScreenState>();
  final GlobalKey<StatisticsScreenState> _statisticsKey = GlobalKey<StatisticsScreenState>();

  // Метод обновления обоих экранов
  void _refreshBothScreens() {
    _transactionsKey.currentState?.loadTransactions();
    _statisticsKey.currentState?.loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Финансовый помощник'),
        backgroundColor: const Color(0xFF1F1F1F),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);
              if (mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          TransactionsScreen(key: _transactionsKey),
          StatisticsScreen(key: _statisticsKey),
          const CurrencyScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) {
            Future.delayed(const Duration(milliseconds: 150), () {
              _statisticsKey.currentState?.loadData();
            });
          }
        },
        backgroundColor: const Color(0xFF1F1F1F),
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Операции'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Статистика'),
          BottomNavigationBarItem(icon: Icon(Icons.currency_exchange), label: 'Курсы'),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
                );
                _refreshBothScreens();
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  // Это ключевой метод! Вызывается каждый раз, когда мы возвращаемся на MainScreen
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshBothScreens();
  }
}