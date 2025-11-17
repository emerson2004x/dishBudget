class Budget {
  final String id;
  final double monthlyBudget;
  final double spent;
  final int year;
  final int month;
  final DateTime updatedAt;

  Budget({
    required this.id,
    required this.monthlyBudget,
    required this.spent,
    required this.year,
    required this.month,
    required this.updatedAt,
  });

  factory Budget.fromMap(Map<String, dynamic> map, String id) {
    return Budget(
      id: id,
      monthlyBudget: (map['monthlyBudget'] ?? 0).toDouble(),
      spent: (map['spent'] ?? 0).toDouble(),
      year: map['year'] ?? DateTime.now().year,
      month: map['month'] ?? DateTime.now().month,
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'monthlyBudget': monthlyBudget,
      'spent': spent,
      'year': year,
      'month': month,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  double get remaining => monthlyBudget - spent;
  double get percentageUsed => monthlyBudget > 0 ? (spent / monthlyBudget) * 100 : 0;
  bool get isOverBudget => spent > monthlyBudget;

  String get monthName {
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return months[month - 1];
  }

  Budget copyWith({
    String? id,
    double? monthlyBudget,
    double? spent,
    int? year,
    int? month,
    DateTime? updatedAt,
  }) {
    return Budget(
      id: id ?? this.id,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      spent: spent ?? this.spent,
      year: year ?? this.year,
      month: month ?? this.month,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Expense {
  final String id;
  final double amount;
  final String description;
  final String category;
  final DateTime date;
  final int year;
  final int month;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.amount,
    required this.description,
    required this.category,
    required this.date,
    required this.year,
    required this.month,
    required this.createdAt,
  });

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      date: map['date'] != null
          ? DateTime.parse(map['date'])
          : DateTime.now(),
      year: map['year'] ?? DateTime.now().year,
      month: map['month'] ?? DateTime.now().month,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'category': category,
      'date': date.toIso8601String(),
      'year': year,
      'month': month,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}

// Categorías predefinidas para gastos
class ExpenseCategory {
  static const String food = 'Comida';
  static const String transportation = 'Transporte';
  static const String entertainment = 'Entretenimiento';
  static const String shopping = 'Compras';
  static const String health = 'Salud';
  static const String utilities = 'Servicios';
  static const String other = 'Otros';

  static List<String> get all => [
    food,
    transportation,
    entertainment,
    shopping,
    health,
    utilities,
    other,
  ];
}