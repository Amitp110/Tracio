class ExpenseEntry {
  final String id;
  final DateTime dateTime;
  final String expenseType;
  final String title;
  final double amount;
  final String status;
  final String? transportMode;
  final double? startKm;
  final double? endKm;
  final String? remark;
  final List<String> imagePaths;

  const ExpenseEntry({
    required this.id,
    required this.dateTime,
    required this.expenseType,
    required this.title,
    required this.amount,
    required this.status,
    this.transportMode,
    this.startKm,
    this.endKm,
    this.remark,
    this.imagePaths = const [],
  });

  ExpenseEntry copyWith({
    String? id,
    DateTime? dateTime,
    String? expenseType,
    String? title,
    double? amount,
    String? status,
    String? transportMode,
    double? startKm,
    double? endKm,
    String? remark,
    List<String>? imagePaths,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      dateTime: dateTime ?? this.dateTime,
      expenseType: expenseType ?? this.expenseType,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      transportMode: transportMode ?? this.transportMode,
      startKm: startKm ?? this.startKm,
      endKm: endKm ?? this.endKm,
      remark: remark ?? this.remark,
      imagePaths: imagePaths ?? this.imagePaths,
    );
  }
}
