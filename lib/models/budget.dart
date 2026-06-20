class Budget {
  final int? id;
  final int month;
  final int year;
  final double totalLimit;

  const Budget({
    this.id,
    required this.month,
    required this.year,
    required this.totalLimit,
  });

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'],
      month: map['month'],
      year: map['year'],
      totalLimit: (map['totalLimit'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'month': month,
      'year': year,
      'totalLimit': totalLimit,
    };
  }
}
