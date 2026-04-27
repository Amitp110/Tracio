class ExpenseTypeItem {
  final String id;
  final String name;

  const ExpenseTypeItem({required this.id, required this.name});

  factory ExpenseTypeItem.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final name = json['category_name']?.toString() ?? '';
    return ExpenseTypeItem(id: id, name: name);
  }
}
