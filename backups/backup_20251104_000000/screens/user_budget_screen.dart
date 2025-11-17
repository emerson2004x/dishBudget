import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/calculation.dart';

class UserBudgetScreen extends StatefulWidget {
  const UserBudgetScreen({super.key});

  @override
  State<UserBudgetScreen> createState() => _UserBudgetScreenState();
}

class _UserBudgetScreenState extends State<UserBudgetScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  
  // Lista de ingredientes con precios en pesos chilenos
  List<Map<String, dynamic>> ingredientes = [
    {'nombre': 'Arroz', 'precio': 1500, 'categoria': 'Granos', 'unidad': 'kg'},
    {'nombre': 'Pollo', 'precio': 4500, 'categoria': 'Carnes', 'unidad': 'kg'},
    {'nombre': 'Tomate', 'precio': 2200, 'categoria': 'Verduras', 'unidad': 'kg'},
    {'nombre': 'Cebolla', 'precio': 1200, 'categoria': 'Verduras', 'unidad': 'kg'},
    {'nombre': 'Papas', 'precio': 800, 'categoria': 'Verduras', 'unidad': 'kg'},
    {'nombre': 'Aceite', 'precio': 2500, 'categoria': 'Condimentos', 'unidad': 'litro'},
    {'nombre': 'Sal', 'precio': 600, 'categoria': 'Condimentos', 'unidad': 'kg'},
    {'nombre': 'Azúcar', 'precio': 1200, 'categoria': 'Dulces', 'unidad': 'kg'},
    {'nombre': 'Harina', 'precio': 900, 'categoria': 'Granos', 'unidad': 'kg'},
    {'nombre': 'Leche', 'precio': 1100, 'categoria': 'Lácteos', 'unidad': 'litro'},
    {'nombre': 'Huevos', 'precio': 150, 'categoria': 'Lácteos', 'unidad': 'unidad'},
    {'nombre': 'Pan', 'precio': 100, 'categoria': 'Granos', 'unidad': 'unidad'},
    {'nombre': 'Coca Cola', 'precio': 1800, 'categoria': 'Bebidas', 'unidad': 'litro'},
    {'nombre': 'Agua', 'precio': 800, 'categoria': 'Bebidas', 'unidad': 'litro'},
    {'nombre': 'Cerveza', 'precio': 1500, 'categoria': 'Bebidas', 'unidad': 'litro'},
  ];

  String _filtroCategoria = 'Todos';
  final List<String> categorias = ['Todos', 'Granos', 'Carnes', 'Verduras', 'Condimentos', 'Dulces', 'Lácteos', 'Bebidas'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lista de Ingredientes',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report, color: Colors.white),
            onPressed: () => _testFirebaseWrite(),
            tooltip: 'Probar Firebase',
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () => _showHistorialCalculos(),
            tooltip: 'Historial de Cálculos',
          ),
          IconButton(
            icon: const Icon(Icons.calculate, color: Colors.white),
            onPressed: () => _showCalculatorDialog(),
            tooltip: 'Calculadora de Ingredientes',
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showAddIngredientDialog(),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 213, 213, 213),
              Color.fromARGB(255, 255, 255, 255),
            ],
          ),
        ),
        child: Column(
          children: [
            // Filtro por categoría
            Container(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<String>(
                initialValue: _filtroCategoria,
                decoration: InputDecoration(
                  labelText: 'Filtrar por categoría',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.filter_list),
                ),
                items: categorias.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _filtroCategoria = value!;
                  });
                },
              ),
            ),
            
            // Lista de ingredientes
            Expanded(
              child: _buildIngredientesList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddIngredientDialog(),
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        tooltip: 'Agregar Ingrediente',
        child: const Icon(Icons.add, color: Color.fromARGB(255, 255, 255, 255)),
      ),
    );
  }

  Widget _buildIngredientesList() {
    List<Map<String, dynamic>> ingredientesFiltrados = _filtroCategoria == 'Todos'
        ? ingredientes
        : ingredientes.where((ing) => ing['categoria'] == _filtroCategoria).toList();

    if (ingredientesFiltrados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_basket_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No hay ingredientes en esta categoría',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ingredientesFiltrados.length,
      itemBuilder: (context, index) {
        final ingrediente = ingredientesFiltrados[index];
        return _buildIngredientCard(ingrediente, index);
      },
    );
  }

  Widget _buildIngredientCard(Map<String, dynamic> ingrediente, int index) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Colors.white,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _getCategoryColor(ingrediente['categoria']),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Icon(
              _getCategoryIcon(ingrediente['categoria']),
              color: Colors.white,
              size: 28,
            ),
          ),
          title: Text(
            ingrediente['nombre'],
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                'Categoría: ${ingrediente['categoria']}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.monetization_on,
                    size: 16,
                    color: Colors.green[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_formatearPesos(ingrediente['precio'].toDouble())} por ${ingrediente['unidad'] ?? 'kg'}',
                    style: TextStyle(
                      color: Colors.green[600],
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: const Row(
                  children: [
                    Icon(Icons.edit, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Editar'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: const Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Eliminar'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'edit') {
                _showEditIngredientDialog(index, ingrediente);
              } else if (value == 'delete') {
                _showDeleteConfirmDialog(index);
              }
            },
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String categoria) {
    switch (categoria) {
      case 'Granos':
        return Colors.brown;
      case 'Carnes':
        return Colors.red;
      case 'Verduras':
        return Colors.green;
      case 'Condimentos':
        return Colors.orange;
      case 'Dulces':
        return Colors.pink;
      case 'Lácteos':
        return Colors.blue;
      case 'Bebidas':
        return Colors.cyan;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String categoria) {
    switch (categoria) {
      case 'Granos':
        return Icons.grain;
      case 'Carnes':
        return Icons.set_meal;
      case 'Verduras':
        return Icons.eco;
      case 'Condimentos':
        return Icons.local_pizza;
      case 'Dulces':
        return Icons.cake;
      case 'Lácteos':
        return Icons.local_drink;
      case 'Bebidas':
        return Icons.sports_bar;
      default:
        return Icons.shopping_basket;
    }
  }

  // Función para formatear precios sin decimales
  String _formatearPesos(double precio) {
    return '\$${precio.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  void _showAddIngredientDialog() {
    _nameController.clear();
    _priceController.clear();
    String selectedCategoria = 'Granos';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'Agregar Ingrediente',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 243, 33, 33),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nombre del ingrediente',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.food_bank),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _priceController,
                    decoration: InputDecoration(
                      labelText: 'Precio por kg',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.attach_money),
                      suffixText: '/kg',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedCategoria,
                    decoration: InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.category),
                    ),
                    items: categorias.skip(1).map((categoria) {
                      return DropdownMenuItem(
                        value: categoria,
                        child: Text(categoria),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategoria = value!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_nameController.text.isNotEmpty && _priceController.text.isNotEmpty) {
                      setState(() {
                        ingredientes.add({
                          'nombre': _nameController.text,
                          'precio': double.tryParse(_priceController.text) ?? 0.0,
                          'categoria': selectedCategoria,
                        });
                      });
                      Navigator.of(context).pop();
                      this.setState(() {}); // Actualizar la pantalla principal
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                  ),
                  child: const Text('Agregar', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditIngredientDialog(int index, Map<String, dynamic> ingrediente) {
    _nameController.text = ingrediente['nombre'];
    _priceController.text = ingrediente['precio'].toString();
    String selectedCategoria = ingrediente['categoria'];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'Editar Ingrediente',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 243, 33, 33),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nombre del ingrediente',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.food_bank),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _priceController,
                    decoration: InputDecoration(
                      labelText: 'Precio por kg',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.attach_money),
                      suffixText: '/kg',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedCategoria,
                    decoration: InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.category),
                    ),
                    items: categorias.skip(1).map((categoria) {
                      return DropdownMenuItem(
                        value: categoria,
                        child: Text(categoria),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategoria = value!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_nameController.text.isNotEmpty && _priceController.text.isNotEmpty) {
                      setState(() {
                        ingredientes[index] = {
                          'nombre': _nameController.text,
                          'precio': double.tryParse(_priceController.text) ?? 0.0,
                          'categoria': selectedCategoria,
                        };
                      });
                      Navigator.of(context).pop();
                      this.setState(() {}); // Actualizar la pantalla principal
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                  ),
                  child: const Text('Guardar', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmDialog(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar eliminación'),
          content: Text('¿Estás seguro de que quieres eliminar "${ingredientes[index]['nombre']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  ingredientes.removeAt(index);
                });
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }





  void _testFirebaseWrite() async {
    final databaseService = DatabaseService();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🧪 Probando escritura en Firebase...'),
        backgroundColor: Colors.blue,
      ),
    );
    
    final success = await databaseService.testFirebaseWrite();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success 
          ? '✅ Prueba de Firebase exitosa! Revisa la consola.' 
          : '❌ Error en prueba de Firebase. Revisa la consola.'),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showHistorialCalculos() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.95,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.all(16),
            child: HistorialCalculos(),
          ),
        );
      },
    );
  }

  void _showCalculatorDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.95,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.all(16),
            child: CalculadoraIngredientes(ingredientes: ingredientes),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // ... (the rest of the CalculadoraIngredientes widget omitted for brevity in backup)
}
