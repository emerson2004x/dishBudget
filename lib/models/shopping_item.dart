class ShoppingItem {
  final String id;
  final String name;
  final double estimatedPrice;
  final double actualPrice;
  final String category;
  final bool purchased;
  final DateTime createdAt;
  final DateTime? purchasedAt;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.estimatedPrice,
    required this.actualPrice,
    required this.category,
    required this.purchased,
    required this.createdAt,
    this.purchasedAt,
  });

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      estimatedPrice: (map['estimatedPrice'] ?? 0).toDouble(),
      actualPrice: (map['actualPrice'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      purchased: map['purchased'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      purchasedAt: map['purchasedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['purchasedAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'estimatedPrice': estimatedPrice,
      'actualPrice': actualPrice,
      'category': category,
      'purchased': purchased,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'purchasedAt': purchasedAt?.millisecondsSinceEpoch,
    };
  }

  double get priceDifference => actualPrice - estimatedPrice;
  bool get costMoreThanExpected => actualPrice > estimatedPrice;

  ShoppingItem copyWith({
    String? id,
    String? name,
    double? estimatedPrice,
    double? actualPrice,
    String? category,
    bool? purchased,
    DateTime? createdAt,
    DateTime? purchasedAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      actualPrice: actualPrice ?? this.actualPrice,
      category: category ?? this.category,
      purchased: purchased ?? this.purchased,
      createdAt: createdAt ?? this.createdAt,
      purchasedAt: purchasedAt ?? this.purchasedAt,
    );
  }
}

// Categorías predefinidas para items de compras
class ShoppingCategory {
  static const String fruits = 'Frutas';
  static const String vegetables = 'Verduras';
  static const String meat = 'Carnes';
  static const String dairy = 'Lácteos';
  static const String grains = 'Granos';
  static const String beverages = 'Bebidas';
  static const String snacks = 'Snacks';
  static const String cleaning = 'Limpieza';
  static const String personal = 'Personal';
  static const String other = 'Otros';

  static List<String> get all => [
    fruits,
    vegetables,
    meat,
    dairy,
    grains,
    beverages,
    snacks,
    cleaning,
    personal,
    other,
  ];
}