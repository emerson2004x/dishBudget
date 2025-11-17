class UserStats {
  final int totalDishes;
  final double totalExpenses;
  final double currentMonthBudget;
  final double currentMonthSpent;
  final int totalShoppingItems;
  final int purchasedItems;

  UserStats({
    required this.totalDishes,
    required this.totalExpenses,
    required this.currentMonthBudget,
    required this.currentMonthSpent,
    required this.totalShoppingItems,
    required this.purchasedItems,
  });

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats(
      totalDishes: map['totalDishes'] ?? 0,
      totalExpenses: (map['totalExpenses'] ?? 0).toDouble(),
      currentMonthBudget: (map['currentMonthBudget'] ?? 0).toDouble(),
      currentMonthSpent: (map['currentMonthSpent'] ?? 0).toDouble(),
      totalShoppingItems: map['totalShoppingItems'] ?? 0,
      purchasedItems: map['purchasedItems'] ?? 0,
    );
  }

  double get budgetRemaining => currentMonthBudget - currentMonthSpent;
  double get budgetPercentageUsed => 
      currentMonthBudget > 0 ? (currentMonthSpent / currentMonthBudget) * 100 : 0;
  bool get isOverBudget => currentMonthSpent > currentMonthBudget;
  int get pendingShoppingItems => totalShoppingItems - purchasedItems;

  factory UserStats.empty() {
    return UserStats(
      totalDishes: 0,
      totalExpenses: 0.0,
      currentMonthBudget: 0.0,
      currentMonthSpent: 0.0,
      totalShoppingItems: 0,
      purchasedItems: 0,
    );
  }
}