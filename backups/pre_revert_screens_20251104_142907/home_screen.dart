import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/user_stats.dart';
import 'budget_screen.dart';

// Simplified, robust HomeScreen to avoid parser issues while preserving behavior.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final DatabaseService _databaseService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final User? user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DishBudget'),
        backgroundColor: const Color.fromARGB(255, 243, 33, 33),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('¡Bienvenido, ${user?.displayName ?? 'Usuario'}!', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(user?.email ?? '', style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet, color: Colors.green),
                title: const Text('Presupuesto'),
                subtitle: const Text('Controla tus gastos'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BudgetScreen())),
              ),
              ListTile(
                leading: const Icon(Icons.analytics, color: Colors.purple),
                title: const Text('Estadísticas'),
                subtitle: const Text('Analiza tus hábitos'),
                onTap: _showStatsDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatsDialog() async {
    try {
      final stats = await _databaseService.getUserStats();
      final userStats = UserStats.fromMap(stats);

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Estadísticas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Platos guardados: ${userStats.totalDishes}'),
              Text('Presupuesto mensual: \$${userStats.currentMonthBudget.toStringAsFixed(2)}'),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cerrar')),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al cargar estadísticas: ${e.toString()}')));
    }
  }
}
