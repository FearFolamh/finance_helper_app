import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  Map<String, dynamic> _rates = {};
  bool _isLoading = false;
  String? _error;
  
  

  // Основные популярные валюты
  final List<String> _popularCurrencies = ['USD', 'EUR', 'GBP', 'CNY', 'TRY', 'KZT', 'BYN'];
  final TextEditingController _amountController = TextEditingController(text: '1');

  Future<void> _fetchRates() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(
        Uri.parse('https://open.er-api.com/v6/latest/RUB'),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _rates = data['rates'] ?? {};
          _isLoading = false;
        });
      } else {
        throw Exception('Сервер вернул код: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = 'Не удалось загрузить курсы валют.\nПроверьте подключение к интернету.';
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchRates();
  }

@override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetchRates,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 20),
                        ElevatedButton(onPressed: _fetchRates, child: const Text('Повторить')),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    // Поле ввода количества рублей
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Количество рублей',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.currency_ruble),
                        ),
                        onChanged: (_) => setState(() {}), // обновляем при вводе
                      ),
                    ),

                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        itemCount: _popularCurrencies.length,
                        itemBuilder: (context, index) {
                          final currency = _popularCurrencies[index];
                          final rate = _rates[currency] ?? 0.0;
                          final amount = double.tryParse(_amountController.text) ?? 1.0;
                          final result = (amount * rate).toStringAsFixed(2);

                          return Card(
                            color: const Color(0xFF1E1E1E),
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: const Icon(Icons.currency_exchange, color: Colors.green),
                              title: Text(currency, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              subtitle: Text('1 RUB = ${rate.toStringAsFixed(2)} $currency'),
                              trailing: Text(
                                '$result $currency',
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}