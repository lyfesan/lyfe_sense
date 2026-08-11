class Expense {
  final String id;
  final String name;
  final DateTime date;
  final double amount;
  final String accountId;
  final String categoryId;
  final String userId;

  Expense({
    required this.id,
    required this.name,
    required this.date,
    required this.amount,
    required this.accountId,
    required this.categoryId,
    required this.userId,
  });

  factory Expense.fromMap(Map<String, dynamic> data, {String? documentId}) {
    DateTime parsedDate;
    if (data['date'] is String) {
      parsedDate = DateTime.tryParse(data['date']) ?? DateTime.now();
    } else if (data['date'] is DateTime) {
      parsedDate = data['date'];
    } else {
      parsedDate = DateTime.now();
    }

    return Expense(
      id: documentId ?? data['\$id'] ?? data['id'] ?? '',
      name: data['name'] as String? ?? '',
      date: parsedDate,
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      accountId: data['accountId'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'date': date.toIso8601String(),
      'amount': amount,
      'accountId': accountId,
      'categoryId': categoryId,
      'userId': userId,
    };
  }

  Expense copyWith({
    String? id,
    String? name,
    double? amount,
    String? accountId,
    String? categoryId,
    DateTime? date,
    String? userId,
  }) {
    return Expense(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      userId: userId ?? this.userId,
    );
  }
}
