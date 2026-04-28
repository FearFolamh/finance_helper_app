class Transaction {
  final String id;
  final double amount;
  final String type; // 'income' или 'expense'
  final String category;
  final DateTime date;
  final String comment;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.comment,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'type': type,
        'category': category,
        'date': date.toIso8601String(),
        'comment': comment,
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'],
        amount: json['amount'],
        type: json['type'],
        category: json['category'],
        date: DateTime.parse(json['date']),
        comment: json['comment'],
      );
}