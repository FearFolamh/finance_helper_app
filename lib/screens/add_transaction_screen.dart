import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/transaction.dart';

class AddTransactionScreen extends StatefulWidget {
  final Transaction? transaction; // для редактирования
  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> 
{
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _commentController = TextEditingController();
  List<String> _categories = ['Еда', 'Транспорт', 'Зарплата', 'Развлечения', 'Здоровье', 'Другое'];

  String _type = 'expense';
  String _category = 'Еда';
  DateTime _selectedDate = DateTime.now();
  bool _important = false; // пример Checkbox

  Future<void> _loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('custom_categories');
    if (saved != null && saved.isNotEmpty) {
      setState(() {
        _categories = saved.toSet().toList(); // убираем возможные дубликаты
      });
    }
  }

Future<void> _saveCategories() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList('custom_categories', _categories);
  }

  @override
  void initState() {
    super.initState();
    _loadCategories().then((_) {
      // Если текущая категория не в списке — сбрасываем на первую
      if (!_categories.contains(_category)) {
        setState(() => _category = _categories.first);
      }
    });

    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toString();
      _commentController.text = widget.transaction!.comment;
      _type = widget.transaction!.type;
      _category = widget.transaction!.category;
      _selectedDate = widget.transaction!.date;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final tx = Transaction(
      id: widget.transaction?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      amount: double.parse(_amountController.text),
      type: _type,
      category: _category,
      date: _selectedDate,
      comment: _commentController.text,
    );

    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('transactions');
    List<Transaction> list = data != null
        ? (jsonDecode(data) as List).map((e) => Transaction.fromJson(e)).toList()
        : [];

    if (widget.transaction != null) {
      list.removeWhere((t) => t.id == tx.id);
    }
    list.add(tx);

    await prefs.setString('transactions', jsonEncode(list.map((e) => e.toJson()).toList()));

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.transaction == null ? 'Новая операция' : 'Редактирование')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // === БЛОК КАТЕГОРИИ (замени полностью) ===
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        items: _categories.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          if (newValue != null) {
                            setState(() => _category = newValue);
                          }
                        },
                        decoration: const InputDecoration(
                          labelText: 'Категория',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.green, size: 32),
                      tooltip: 'Добавить новую категорию',
                      onPressed: () async {
                        final TextEditingController dialogController = TextEditingController();

                        final String? newCat = await showDialog<String>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Новая категория'),
                            content: TextField(
                              controller: dialogController,
                              autofocus: true,
                              decoration: const InputDecoration(
                                hintText: 'Введите название категории',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Отмена'),
                              ),
                              TextButton(
                                onPressed: () {
                                  final text = dialogController.text.trim();
                                  if (text.isNotEmpty && !_categories.contains(text)) {
                                    Navigator.pop(ctx, text);
                                  } else if (text.isNotEmpty) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      const SnackBar(content: Text('Такая категория уже существует')),
                                    );
                                  }
                                },
                                child: const Text('Добавить'),
                              ),
                            ],
                          ),
                        );

                        if (newCat != null && newCat.isNotEmpty) {
                          setState(() {
                            _categories.add(newCat);
                            _category = newCat;        // сразу выбираем новую категорию
                          });
                          await _saveCategories();     // сохраняем список категорий
                        }
                      },
                    ),
                  ],
                ),

                // === БЛОК ВЫБОРА ДОХОД / РАСХОД (замени полностью) ===
                const SizedBox(height: 16),
                const Text('Тип операции', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Расход'),
                        value: 'expense',
                        groupValue: _type,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _type = value);
                          }
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Доход'),
                        value: 'income',
                        groupValue: _type,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _type = value);
                          }
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(labelText: 'Сумма'),
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || double.tryParse(v) == null || double.parse(v) <= 0)
                      ? 'Введите корректную сумму'
                      : null,
                ),

                ListTile(
                  title: Text('Дата: ${DateFormat('dd.MM.yyyy').format(_selectedDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                ),

                TextFormField(
                  controller: _commentController,
                  decoration: const InputDecoration(labelText: 'Комментарий'),
                  maxLines: 3,
                ),

                CheckboxListTile(
                  title: const Text('Важная операция'),
                  value: _important,
                  onChanged: (v) => setState(() => _important = v ?? false),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('Сохранить'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}