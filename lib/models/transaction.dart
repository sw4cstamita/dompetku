class TransactionModel {
  final int? id;
  final double amount;
  final String type;
  final int categoryId;
  final String date;
  final String note;

  const TransactionModel({
    this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    required this.note,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      amount: (map['amount'] as num).toDouble(),
      type: map['type'],
      categoryId: map['categoryId'],
      date: map['date'],
      note: map['note'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'type': type,
      'categoryId': categoryId,
      'date': date,
      'note': note,
    };
  }
}
