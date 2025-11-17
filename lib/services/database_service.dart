import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/calculation.dart';
import '../firebase_options.dart';
import 'crashlytics_service.dart';
import 'performance_service.dart';

class DatabaseService {
  // Use instanceFor with explicit databaseURL so the web implementation
  // receives the correct Realtime Database URL. This avoids the
  // "Cannot parse Firebase url" error when the web SDK couldn't infer
  // the DB host from options.
  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: DefaultFirebaseOptions.currentPlatform.databaseURL,
  );
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Obtener referencia a la base de datos del usuario actual
  DatabaseReference? get _userRef {
    final user = _auth.currentUser;
    if (user != null) {
      return _database.ref('users/${user.uid}');
    }
    return null;
  }

  // Obtener referencia a la rama de admins. Si adminId es null, usa el uid del usuario actual.
  DatabaseReference? _adminRef([String? adminId]) {
    final uid = adminId ?? _auth.currentUser?.uid;
    if (uid != null) return _database.ref('admins/$uid');
    return null;
  }

  // CRUD para Platos
  
  // Crear un nuevo plato
  Future<String?> createDish({
    required String name,
    required String description,
    required double price,
    required String category,
    String? imageUrl,
  }) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      final dishRef = userRef.child('dishes').push();
      final dishData = {
        'id': dishRef.key,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'imageUrl': imageUrl,
        'createdAt': ServerValue.timestamp,
        'updatedAt': ServerValue.timestamp,
      };

      await dishRef.set(dishData);
      return dishRef.key;
    } catch (e) {
      print('Error al crear plato: $e');
      return null;
    }
  }

  // Obtener todos los platos del usuario
  Stream<List<Map<String, dynamic>>> getDishes() {
    final userRef = _userRef;
    if (userRef == null) {
      return Stream.value([]);
    }

    return userRef.child('dishes').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <Map<String, dynamic>>[];

      final dishesMap = Map<String, dynamic>.from(data as Map);
      return dishesMap.entries.map((entry) {
        final dishData = Map<String, dynamic>.from(entry.value as Map);
        return dishData;
      }).toList();
    });
  }

  // Actualizar un plato
  Future<bool> updateDish(String dishId, Map<String, dynamic> updates) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      updates['updatedAt'] = ServerValue.timestamp;
      await userRef.child('dishes/$dishId').update(updates);
      return true;
    } catch (e) {
      print('Error al actualizar plato: $e');
      return false;
    }
  }

  // Eliminar un plato
  Future<bool> deleteDish(String dishId) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      await userRef.child('dishes/$dishId').remove();
      return true;
    } catch (e) {
      print('Error al eliminar plato: $e');
      return false;
    }
  }

  // CRUD para Presupuesto

  // Crear/Actualizar presupuesto mensual
  Future<bool> setBudget({
    required double monthlyBudget,
    required int year,
    required int month,
  }) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      final budgetKey = '$year-${month.toString().padLeft(2, '0')}';
      final budgetData = {
        'monthlyBudget': monthlyBudget,
        'year': year,
        'month': month,
        'spent': 0.0,
        'updatedAt': ServerValue.timestamp,
      };

      await userRef.child('budgets/$budgetKey').set(budgetData);
      return true;
    } catch (e) {
      print('Error al establecer presupuesto: $e');
      return false;
    }
  }

  // Obtener presupuesto del mes actual
  Stream<Map<String, dynamic>?> getCurrentBudget() {
    final userRef = _userRef;
    if (userRef == null) {
      return Stream.value(null);
    }

    final now = DateTime.now();
    final budgetKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    return userRef.child('budgets/$budgetKey').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return null;
      return Map<String, dynamic>.from(data as Map);
    });
  }

  // Agregar gasto al presupuesto
  Future<bool> addExpense({
    required double amount,
    required String description,
    required String category,
  }) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      final now = DateTime.now();
      final budgetKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';

      // Crear el gasto
      final expenseRef = userRef.child('expenses').push();
      final expenseData = {
        'id': expenseRef.key,
        'amount': amount,
        'description': description,
        'category': category,
        'date': now.toIso8601String(),
        'year': now.year,
        'month': now.month,
        'createdAt': ServerValue.timestamp,
      };

      await expenseRef.set(expenseData);

      // Actualizar el presupuesto
      final budgetRef = userRef.child('budgets/$budgetKey');
      await budgetRef.child('spent').set(ServerValue.increment(amount));

      return true;
    } catch (e) {
      print('Error al agregar gasto: $e');
      return false;
    }
  }

  // Obtener gastos del mes actual
  Stream<List<Map<String, dynamic>>> getCurrentExpenses() {
    final userRef = _userRef;
    if (userRef == null) {
      return Stream.value([]);
    }

    final now = DateTime.now();
    return userRef
        .child('expenses')
        .orderByChild('year')
        .equalTo(now.year)
        .onValue
        .map((event) {
      final data = event.snapshot.value;
      if (data == null) return <Map<String, dynamic>>[];

      final expensesMap = Map<String, dynamic>.from(data as Map);
      final currentMonthExpenses = expensesMap.entries
          .map((entry) => Map<String, dynamic>.from(entry.value as Map))
          .where((expense) => expense['month'] == now.month)
          .toList();

      // Ordenar por fecha descendente
      currentMonthExpenses.sort((a, b) => 
          DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])));
      
      return currentMonthExpenses;
    });
  }

  // CRUD para Lista de Compras

  // Crear item en lista de compras
  Future<String?> createShoppingItem({
    required String name,
    required double estimatedPrice,
    required String category,
  }) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      final itemRef = userRef.child('shopping_list').push();
      final itemData = {
        'id': itemRef.key,
        'name': name,
        'estimatedPrice': estimatedPrice,
        'category': category,
        'purchased': false,
        'actualPrice': 0.0,
        'createdAt': ServerValue.timestamp,
      };

      await itemRef.set(itemData);
      return itemRef.key;
    } catch (e) {
      print('Error al crear item de compras: $e');
      return null;
    }
  }

  // Obtener lista de compras
  Stream<List<Map<String, dynamic>>> getShoppingList() {
    final userRef = _userRef;
    if (userRef == null) {
      return Stream.value([]);
    }

    return userRef.child('shopping_list').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <Map<String, dynamic>>[];

      final itemsMap = Map<String, dynamic>.from(data as Map);
      final items = itemsMap.entries.map((entry) {
        return Map<String, dynamic>.from(entry.value as Map);
      }).toList();

      // Ordenar: no comprados primero
      items.sort((a, b) {
        if (a['purchased'] == b['purchased']) {
          return 0;
        }
        return a['purchased'] ? 1 : -1;
      });

      return items;
    });
  }

  // Marcar item como comprado
  Future<bool> markItemAsPurchased(String itemId, double actualPrice) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      await userRef.child('shopping_list/$itemId').update({
        'purchased': true,
        'actualPrice': actualPrice,
        'purchasedAt': ServerValue.timestamp,
      });

      return true;
    } catch (e) {
      print('Error al marcar item como comprado: $e');
      return false;
    }
  }

  // Eliminar item de lista de compras
  Future<bool> deleteShoppingItem(String itemId) async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      await userRef.child('shopping_list/$itemId').remove();
      return true;
    } catch (e) {
      print('Error al eliminar item de compras: $e');
      return false;
    }
  }

  // Obtener estadísticas del usuario
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final userRef = _userRef;
      if (userRef == null) throw Exception('Usuario no autenticado');

      final snapshot = await userRef.get();
      final userData = snapshot.value;
      if (userData == null) {
        return {
          'totalDishes': 0,
          'totalExpenses': 0.0,
          'currentMonthBudget': 0.0,
          'currentMonthSpent': 0.0,
        };
      }

      final data = Map<String, dynamic>.from(userData as Map);
      
      // Contar platos
      final dishes = data['dishes'] as Map?;
      final totalDishes = dishes?.length ?? 0;

      // Calcular gastos del mes actual
      final now = DateTime.now();
      final expenses = data['expenses'] as Map?;
      double totalExpenses = 0.0;
      
      if (expenses != null) {
        for (var expense in expenses.values) {
          final expenseData = Map<String, dynamic>.from(expense as Map);
          if (expenseData['year'] == now.year && expenseData['month'] == now.month) {
            totalExpenses += (expenseData['amount'] as num).toDouble();
          }
        }
      }

      // Obtener presupuesto del mes actual
      final budgetKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      final budgets = data['budgets'] as Map?;
      final currentBudget = budgets?[budgetKey] as Map?;
      
      return {
        'totalDishes': totalDishes,
        'totalExpenses': totalExpenses,
        'currentMonthBudget': currentBudget?['monthlyBudget'] ?? 0.0,
        'currentMonthSpent': currentBudget?['spent'] ?? 0.0,
      };
    } catch (e) {
      print('Error al obtener estadísticas: $e');
      return {
        'totalDishes': 0,
        'totalExpenses': 0.0,
        'currentMonthBudget': 0.0,
        'currentMonthSpent': 0.0,
      };
    }
  }

  // Simple connectivity test: write a small marker to the user's node
  Future<bool> testFirebaseWrite() async {
    try {
      final userRef = _userRef;
      if (userRef == null) return false;
      await userRef.child('__test_connection').set({'ts': ServerValue.timestamp});
      return true;
    } catch (e) {
      print('Error testFirebaseWrite: $e');
      return false;
    }
  }

  // Calculations CRUD
  Future<String?> createCalculation(Calculation calculation) async {
    return await PerformanceService.measureDatabaseOperation(
      operationType: 'create_calculation',
      attributes: {
        'ingredient_count': calculation.ingredientes.length.toString(),
        'user_type': 'regular',
      },
      operation: () async {
        try {
          final userRef = _userRef;
          if (userRef == null) return null;
          final ref = userRef.child('calculations').push();
          final map = calculation.toMap();
          map['id'] = ref.key;
          await ref.set(map);
          
          // Log éxito en Crashlytics
          await CrashlyticsService.logCalculationSuccess(
            ingredientCount: calculation.ingredientes.length,
            totalCost: calculation.total,
            calculationName: calculation.nombre,
          );
          
          return ref.key;
        } catch (e, stackTrace) {
          print('Error createCalculation: $e');
          
          // Reportar error a Crashlytics
          await CrashlyticsService.reportCalculationError(
            errorType: 'CreateCalculationError',
            errorMessage: e.toString(),
            calculationData: {
              'calculation_name': calculation.nombre,
              'ingredients_count': calculation.ingredientes.length,
              'total_cost': calculation.total,
            },
            stackTrace: stackTrace,
          );
          
          return null;
        }
      },
    );
  }

  /// Crear cálculo en la rama de admins (para la interfaz de administradores).
  Future<String?> createCalculationForAdmin(Calculation calculation, {String? adminId}) async {
    try {
      // Usar el adminId proporcionado, no el uid del usuario actual
      if (adminId == null || adminId.isEmpty) {
        print('Error: adminId no proporcionado');
        await CrashlyticsService.reportCalculationError(
          errorType: 'AdminCalculationError',
          errorMessage: 'AdminId no proporcionado',
          calculationData: {'calculation_name': calculation.nombre},
        );
        return null;
      }
      
      final ref = _database.ref('admins/$adminId/calculations').push();
      final map = calculation.toMap();
      map['id'] = ref.key;
      
      print('🔥 Guardando en ruta: admins/$adminId/calculations/${ref.key}');
      await ref.set(map);
      print('🔥 Guardado exitoso con ID: ${ref.key}');
      
      // Log éxito en Crashlytics
      await CrashlyticsService.logCalculationSuccess(
        ingredientCount: calculation.ingredientes.length,
        totalCost: calculation.total,
        calculationName: calculation.nombre,
      );
      
      return ref.key;
    } catch (e, stackTrace) {
      print('Error createCalculationForAdmin: $e');
      
      // Reportar error a Crashlytics
      await CrashlyticsService.reportCalculationError(
        errorType: 'CreateAdminCalculationError',
        errorMessage: e.toString(),
        calculationData: {
          'admin_id': adminId ?? 'null',
          'calculation_name': calculation.nombre,
          'ingredients_count': calculation.ingredientes.length,
          'total_cost': calculation.total,
        },
        stackTrace: stackTrace,
      );
      
      return null;
    }
  }

  Stream<List<Calculation>> getCalculations() {
    final userRef = _userRef;
    if (userRef == null) return Stream.value(<Calculation>[]);

    return userRef.child('calculations').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <Calculation>[];
      final map = Map<String, dynamic>.from(data as Map);
      return map.entries.map((e) {
        final value = Map<String, dynamic>.from(e.value as Map);
        return Calculation.fromMap(value);
      }).toList();
    });
  }

  /// Obtener cálculos desde la rama admins (para vistas de admin).
  Stream<List<Calculation>> getCalculationsForAdmin([String? adminId]) {
    final adminRef = _adminRef(adminId);
    if (adminRef == null) return Stream.value(<Calculation>[]);

    return adminRef.child('calculations').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <Calculation>[];
      final map = Map<String, dynamic>.from(data as Map);
      return map.entries.map((e) {
        final value = Map<String, dynamic>.from(e.value as Map);
        return Calculation.fromMap(value);
      }).toList();
    });
  }

  Future<bool> updateCalculation(String id, Calculation calculation) async {
    try {
      final userRef = _userRef;
      if (userRef == null) return false;
      final map = calculation.toMap();
      await userRef.child('calculations/$id').set(map);
      return true;
    } catch (e) {
      print('Error updateCalculation: $e');
      return false;
    }
  }

  Future<bool> deleteCalculation(String id) async {
    try {
      final userRef = _userRef;
      if (userRef == null) return false;
      await userRef.child('calculations/$id').remove();
      
      await CrashlyticsService.log('Cálculo eliminado: $id');
      
      return true;
    } catch (e, stackTrace) {
      print('Error deleteCalculation: $e');
      
      await CrashlyticsService.reportCalculationError(
        errorType: 'DeleteCalculationError',
        errorMessage: e.toString(),
        calculationData: {'calculation_id': id},
        stackTrace: stackTrace,
      );
      
      return false;
    }
  }

  /// Actualizar cálculo en la rama de admins
  Future<bool> updateCalculationForAdmin(String id, Calculation calculation, {String? adminId}) async {
    try {
      if (adminId == null || adminId.isEmpty) {
        print('Error: adminId no proporcionado');
        return false;
      }
      
      final ref = _database.ref('admins/$adminId/calculations/$id');
      final map = calculation.toMap();
      
      print('🔥 Actualizando en ruta: admins/$adminId/calculations/$id');
      await ref.set(map);
      print('🔥 Actualización exitosa');
      
      return true;
    } catch (e) {
      print('Error updateCalculationForAdmin: $e');
      return false;
    }
  }

  /// Eliminar cálculo en la rama de admins
  Future<bool> deleteCalculationForAdmin(String id, {String? adminId}) async {
    try {
      if (adminId == null || adminId.isEmpty) {
        print('Error: adminId no proporcionado');
        return false;
      }
      
      final ref = _database.ref('admins/$adminId/calculations/$id');
      
      print('🔥 Eliminando en ruta: admins/$adminId/calculations/$id');
      await ref.remove();
      print('🔥 Eliminación exitosa');
      
      return true;
    } catch (e) {
      print('Error deleteCalculationForAdmin: $e');
      return false;
    }
  }

  // Provide simple statistics about calculations
  Future<Map<String, dynamic>> getCalculationStats() async {
    try {
      final userRef = _userRef;
      if (userRef == null) return {'total': 0, 'lastTotal': 0.0};
      final snap = await userRef.child('calculations').get();
      final data = snap.value;
      if (data == null) return {'total': 0, 'lastTotal': 0.0};
      final map = Map<String, dynamic>.from(data as Map);
      final calculations = map.entries.map((e) => Calculation.fromMap(Map<String, dynamic>.from(e.value as Map))).toList();
      calculations.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
      return {'total': calculations.length, 'lastTotal': calculations.isNotEmpty ? calculations.first.total : 0.0};
    } catch (e) {
      print('Error getCalculationStats: $e');
      return {'total': 0, 'lastTotal': 0.0};
    }
  }

  // CRUD para Ingredientes
  
  // Obtener todos los ingredientes
  Future<List<Map<String, dynamic>>> getIngredientes() async {
    try {
      final userRef = _userRef;
      if (userRef == null) return [];
      
      final snap = await userRef.child('ingredientes').get();
      final data = snap.value;
      if (data == null) return [];
      
      final map = Map<String, dynamic>.from(data as Map);
      return map.entries.map((e) {
        final value = Map<String, dynamic>.from(e.value as Map);
        value['id'] = e.key;
        return value;
      }).toList();
    } catch (e) {
      print('Error getIngredientes: $e');
      return [];
    }
  }

  // Agregar un ingrediente
  Future<String?> addIngrediente(Map<String, dynamic> ingrediente) async {
    try {
      final userRef = _userRef;
      if (userRef == null) return null;
      
      final ref = userRef.child('ingredientes').push();
      ingrediente['id'] = ref.key;
      ingrediente['createdAt'] = ServerValue.timestamp;
      await ref.set(ingrediente);
      return ref.key;
    } catch (e) {
      print('Error addIngrediente: $e');
      return null;
    }
  }

  // Actualizar un ingrediente
  Future<bool> updateIngrediente(String id, Map<String, dynamic> updates) async {
    try {
      final userRef = _userRef;
      if (userRef == null) return false;
      
      updates['updatedAt'] = ServerValue.timestamp;
      await userRef.child('ingredientes/$id').update(updates);
      return true;
    } catch (e) {
      print('Error updateIngrediente: $e');
      return false;
    }
  }

  // Eliminar un ingrediente
  Future<bool> deleteIngrediente(String id) async {
    try {
      final userRef = _userRef;
      if (userRef == null) return false;
      
      await userRef.child('ingredientes/$id').remove();
      return true;
    } catch (e) {
      print('Error deleteIngrediente: $e');
      return false;
    }
  }
}