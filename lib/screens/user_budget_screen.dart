import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';
import '../models/calculation.dart';
import 'price_comparison_screen.dart';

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
    {'nombre': 'Arroz', 'precio': 1500, 'categoria': 'Granos', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Pollo', 'precio': 4500, 'categoria': 'Carnes', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Tomate', 'precio': 2200, 'categoria': 'Verduras', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Cebolla', 'precio': 1200, 'categoria': 'Verduras', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Papas', 'precio': 800, 'categoria': 'Verduras', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
  {'nombre': 'Aceite', 'precio': 2500, 'categoria': 'Condimentos', 'unidad': 'litro', 'fechaElaboracion': null, 'fechaVencimiento': null},
  {'nombre': 'Sal', 'precio': 600, 'categoria': 'Condimentos', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
  {'nombre': 'Azúcar', 'precio': 1200, 'categoria': 'Dulces', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
  {'nombre': 'Harina', 'precio': 900, 'categoria': 'Granos', 'unidad': 'kg', 'fechaElaboracion': null, 'fechaVencimiento': null},
  {'nombre': 'Leche', 'precio': 1100, 'categoria': 'Lácteos', 'unidad': 'litro', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Huevos', 'precio': 150, 'categoria': 'Lácteos', 'unidad': 'unidad', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Pan', 'precio': 100, 'categoria': 'Granos', 'unidad': 'unidad', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Coca Cola', 'precio': 1800, 'categoria': 'Bebidas', 'unidad': 'litro', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Agua', 'precio': 800, 'categoria': 'Bebidas', 'unidad': 'litro', 'fechaElaboracion': null, 'fechaVencimiento': null},
    {'nombre': 'Cerveza', 'precio': 1500, 'categoria': 'Bebidas', 'unidad': 'litro', 'fechaElaboracion': null, 'fechaVencimiento': null},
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
            icon: const Icon(Icons.show_chart, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PriceComparisonScreen(misIngredientes: ingredientes),
                ),
              );
            },
            tooltip: 'Comparación de Precios',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await AuthService().signOut();
              if (!mounted) return;
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
            },
            tooltip: 'Salir al login',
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
      body: Stack(
        children: [
          Container(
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
          // Número de página
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'Página 3',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CAF50),
                ),
              ),
            ),
          ),
        ],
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
    // Simplified ingredient card: show name, category and an edit button.
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: _getCategoryColor(ingrediente['categoria']),
          child: Icon(_getCategoryIcon(ingrediente['categoria']), color: Colors.white),
        ),
        title: Text(ingrediente['nombre'] ?? ''),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${ingrediente['categoria'] ?? ''} • ${_formatearPesos((ingrediente['precio'] ?? 0).toDouble())}'),
            if (ingrediente['fechaElaboracion'] != null || ingrediente['fechaVencimiento'] != null)
              const SizedBox(height: 6),
            if (ingrediente['fechaElaboracion'] != null || ingrediente['fechaVencimiento'] != null)
              Text(
                '${ingrediente['fechaElaboracion'] != null ? 'Elab: ${_formatShortDate(ingrediente['fechaElaboracion'])}' : ''}${(ingrediente['fechaElaboracion'] != null && ingrediente['fechaVencimiento'] != null) ? ' • ' : ''}${ingrediente['fechaVencimiento'] != null ? 'Ven: ${_formatShortDate(ingrediente['fechaVencimiento'])}' : ''}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: Colors.blue),
          tooltip: 'Editar',
          onPressed: () => _showEditIngredientDialog(index, ingrediente),
        ),
      ),
    );
  }

  String _formatShortDate(dynamic value) {
    if (value == null) return '';
    DateTime? d;
    if (value is DateTime) d = value;
    else if (value is String) {
      try {
        d = DateTime.parse(value);
      } catch (_) {
        return value.toString();
      }
    } else return value.toString();

    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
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
    DateTime? selectedFechaElab;
    DateTime? selectedFechaVenc;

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
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedFechaElab ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() {
                                selectedFechaElab = picked;
                              });
                            }
                          },
                          child: Text(selectedFechaElab != null ? 'Elab: ${_formatShortDate(selectedFechaElab)}' : 'Fecha Elaboración'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedFechaVenc ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() {
                                selectedFechaVenc = picked;
                              });
                            }
                          },
                          child: Text(selectedFechaVenc != null ? 'Ven: ${_formatShortDate(selectedFechaVenc)}' : 'Fecha Vencimiento'),
                        ),
                      ),
                    ],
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
                          'fechaElaboracion': selectedFechaElab,
                          'fechaVencimiento': selectedFechaVenc,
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
  DateTime? selectedFechaElab = ingrediente['fechaElaboracion'] is String
    ? DateTime.tryParse(ingrediente['fechaElaboracion'])
    : ingrediente['fechaElaboracion'];
  DateTime? selectedFechaVenc = ingrediente['fechaVencimiento'] is String
    ? DateTime.tryParse(ingrediente['fechaVencimiento'])
    : ingrediente['fechaVencimiento'];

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
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedFechaElab ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() {
                                selectedFechaElab = picked;
                              });
                            }
                          },
                          child: Text(selectedFechaElab != null ? 'Elab: ${_formatShortDate(selectedFechaElab)}' : 'Fecha Elaboración'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedFechaVenc ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setState(() {
                                selectedFechaVenc = picked;
                              });
                            }
                          },
                          child: Text(selectedFechaVenc != null ? 'Ven: ${_formatShortDate(selectedFechaVenc)}' : 'Fecha Vencimiento'),
                        ),
                      ),
                    ],
                  ),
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
                          'fechaElaboracion': selectedFechaElab,
                          'fechaVencimiento': selectedFechaVenc,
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

  // Deletion of ingredients from the main list is not available to standard users.
  // The confirm/delete dialog was intentionally removed to prevent users from
  // accidentally removing data. If admin-only deletion is required later,
  // implement it behind proper admin checks.







  // The interactive "probar firebase" button was removed from the app bar
  // per design — keep direct service calls in the save flow instead.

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
}

class CalculadoraIngredientes extends StatefulWidget {
  final List<Map<String, dynamic>> ingredientes;

  const CalculadoraIngredientes({super.key, required this.ingredientes});

  @override
  State<CalculadoraIngredientes> createState() => _CalculadoraIngredientesState();
}

class _CalculadoraIngredientesState extends State<CalculadoraIngredientes> {
  final DatabaseService _databaseService = DatabaseService();
  final TextEditingController _cantidadController = TextEditingController();
  List<Map<String, dynamic>> ingredientesSeleccionados = [];
  String operacion = '+';
  double resultado = 0.0;
  String historialOperaciones = '';

  // Función para formatear precios en pesos chilenos
  String formatearPesos(double precio) {
    return '\$${precio.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  // Función para obtener el símbolo de unidad
  String obtenerSimboloUnidad(String unidad) {
    switch (unidad) {
      case 'kg':
        return 'kg';
      case 'litro':
        return 'L';
      case 'unidad':
        return 'un';
      default:
        return unidad;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Título
        Container(
          padding: const EdgeInsets.all(16),
          child: const Text(
            ' Calculadora de Ingredientes',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 243, 33, 33),
            ),
          ),
        ),
        
        // Resultado actual
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Column(
            children: [
              const Text(
                'Total Calculado:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatearPesos(resultado),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              if (historialOperaciones.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  historialOperaciones,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),

        // Selección de ingrediente y cantidad
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Selector de ingrediente
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Seleccionar Ingrediente:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          itemCount: widget.ingredientes.length,
                          itemBuilder: (context, index) {
                            final ingrediente = widget.ingredientes[index];
                            return Card(
                              child: ListTile(
                                leading: Icon(
                                  _getCategoryIcon(ingrediente['categoria']),
                                  color: _getCategoryColor(ingrediente['categoria']),
                                ),
                                title: Text(ingrediente['nombre']),
                                subtitle: Text('${formatearPesos((ingrediente['precio'] ?? 0).toDouble())} / ${obtenerSimboloUnidad(ingrediente['unidad'])}'),
                                trailing: SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: ElevatedButton(
                                    onPressed: () => _mostrarDialogoCantidad(ingrediente),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Icon(Icons.add, size: 20),
                                  ),
                                ),
                                onTap: () => _mostrarDialogoCantidad(ingrediente),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Operaciones matemáticas
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Operaciones:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildOperationButton('+', 'Sumar'),
                          _buildOperationButton('-', 'Restar'),
                          _buildOperationButton('×', 'Multiplicar'),
                          _buildOperationButton('÷', 'Dividir'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _calcularPorcentaje,
                            icon: const Icon(Icons.percent),
                            label: const Text('% del Total'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _limpiarCalculadora,
                            icon: const Icon(Icons.clear),
                            label: const Text('Limpiar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Lista de ingredientes seleccionados
                if (ingredientesSeleccionados.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ingredientes en el Cálculo:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...ingredientesSeleccionados.map((item) => Card(
                          child: ListTile(
                            leading: Icon(
                              _getCategoryIcon(item['categoria']),
                              color: _getCategoryColor(item['categoria']),
                            ),
                            title: Text(item['nombre']),
                            subtitle: Text('${item['cantidad']} ${obtenerSimboloUnidad(item['unidad'])} × ${formatearPesos(item['precio'])} = ${formatearPesos(item['total'])}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _eliminarIngrediente(item),
                            ),
                          ),
                        )).toList(),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Botones de acción
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cerrar'),
              ),
              ElevatedButton(
                onPressed: _guardarCalculo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Guardar Cálculo'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOperationButton(String symbol, String tooltip) {
    bool isSelected = operacion == symbol;
    return ElevatedButton(
      onPressed: () {
        setState(() {
          operacion = symbol;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? const Color.fromARGB(255, 243, 33, 33) : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black,
      ),
      child: Text(
        symbol,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _mostrarDialogoCantidad(Map<String, dynamic> ingrediente) {
    TextEditingController cantidadController = TextEditingController();
    String unidad = ingrediente['unidad'];
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                _getCategoryIcon(ingrediente['categoria']),
                color: _getCategoryColor(ingrediente['categoria']),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ingrediente['nombre'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.attach_money, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      'Precio: ${formatearPesos((ingrediente['precio'] ?? 0).toDouble())} por ${obtenerSimboloUnidad(ingrediente['unidad'] ?? 'kg')}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cantidadController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Cantidad',
                  hintText: 'Ej: 1.5',
                  suffixText: obtenerSimboloUnidad(unidad),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: Icon(_getUnitIcon(unidad)),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Unidad: ${_getUnitDescription(unidad)}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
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
                if (cantidadController.text.isNotEmpty) {
                  double cantidad = double.tryParse(cantidadController.text) ?? 0;
                  if (cantidad > 0) {
                    Navigator.of(context).pop();
                    _agregarIngredienteConCantidad(ingrediente, cantidad, unidad);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('La cantidad debe ser mayor a 0')),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor ingresa una cantidad')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                foregroundColor: Colors.white,
              ),
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );
  }

  IconData _getUnitIcon(String unidad) {
    switch (unidad) {
      case 'kg':
        return Icons.monitor_weight;
      case 'litro':
        return Icons.local_drink;
      case 'unidad':
        return Icons.looks_one;
      default:
        return Icons.straighten;
    }
  }

  String _getUnitDescription(String unidad) {
    switch (unidad) {
      case 'kg':
        return 'Kilogramos (peso)';
      case 'litro':
        return 'Litros (volumen)';
      case 'unidad':
        return 'Unidades individuales';
      default:
        return unidad;
    }
  }

  void _agregarIngredienteConCantidad(Map<String, dynamic> ingrediente, double cantidad, String unidad) {
    double precio = (ingrediente['precio'] ?? 0).toDouble();
    double total = precio * cantidad;

    setState(() {
      ingredientesSeleccionados.add({
        'nombre': ingrediente['nombre'],
        'precio': precio,
        'cantidad': cantidad,
        'total': total,
        'categoria': ingrediente['categoria'],
        'unidad': unidad,
        'fechaElaboracion': ingrediente['fechaElaboracion'],
        'fechaVencimiento': ingrediente['fechaVencimiento'],
      });
      
      _calcularResultado();
    });
  }

  void _eliminarIngrediente(Map<String, dynamic> item) {
    setState(() {
      ingredientesSeleccionados.remove(item);
      _calcularResultado();
    });
  }

  void _calcularResultado() {
    if (ingredientesSeleccionados.isEmpty) {
      resultado = 0.0;
      historialOperaciones = '';
      return;
    }

    double total = 0.0;
    List<String> operaciones = [];

    for (int i = 0; i < ingredientesSeleccionados.length; i++) {
      double valorItem = ingredientesSeleccionados[i]['total'];
      
      if (i == 0) {
        total = valorItem;
        operaciones.add('${ingredientesSeleccionados[i]['nombre']}: ${formatearPesos(valorItem)}');
      } else {
        switch (operacion) {
          case '+':
            total += valorItem;
            operaciones.add('+ ${formatearPesos(valorItem)}');
            break;
          case '-':
            total -= valorItem;
            operaciones.add('- ${formatearPesos(valorItem)}');
            break;
          case '×':
            total *= valorItem;
            operaciones.add('× ${formatearPesos(valorItem)}');
            break;
          case '÷':
            if (valorItem != 0) {
              total /= valorItem;
              operaciones.add('÷ ${formatearPesos(valorItem)}');
            }
            break;
        }
      }
    }

    setState(() {
      resultado = total;
      historialOperaciones = operaciones.join(' ');
    });
  }

  void _calcularPorcentaje() {
    if (ingredientesSeleccionados.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        TextEditingController porcentajeController = TextEditingController();
        return AlertDialog(
          title: const Text('Calcular Porcentaje'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total actual: ${formatearPesos(resultado)}'),
              const SizedBox(height: 16),
              TextField(
                controller: porcentajeController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Porcentaje (%)',
                  border: OutlineInputBorder(),
                  suffixText: '%',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                double porcentaje = double.tryParse(porcentajeController.text) ?? 0;
                double porcentajeDelTotal = (resultado * porcentaje) / 100;
                
                setState(() {
                  resultado = porcentajeDelTotal;
                  historialOperaciones += ' → ${porcentaje}% = \$${porcentajeDelTotal.toStringAsFixed(2)}';
                });
                
                Navigator.pop(context);
              },
              child: const Text('Calcular'),
            ),
          ],
        );
      },
    );
  }

  void _limpiarCalculadora() {
    setState(() {
      ingredientesSeleccionados.clear();
      resultado = 0.0;
      historialOperaciones = '';
      operacion = '+';
    });
  }

  void _guardarCalculo() async {
    if (ingredientesSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay ingredientes para guardar'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Mostrar diálogo para ingresar nombre y descripción del cálculo
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _DialogoGuardarCalculo(),
    );

    if (!mounted) return;

    if (result == null) return;

    // Mostrar indicador de carga
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 16),
            Text('Guardando cálculo...'),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 10),
      ),
    );

    try {
      // Convertir ingredientes seleccionados a CalculationItem
      final items = ingredientesSeleccionados.map((item) {
        return CalculationItem(
          nombre: item['nombre'] ?? '',
          precio: (item['precio'] ?? 0).toDouble(),
          cantidad: (item['cantidad'] ?? 0).toDouble(),
          unidad: item['unidad'] ?? '',
          categoria: item['categoria'] ?? '',
          subtotal: (item['total'] ?? 0).toDouble(), // Corregido: usar 'total' en lugar de 'subtotal'
          fechaElaboracion: item['fechaElaboracion'],
          fechaVencimiento: item['fechaVencimiento'],
        );
      }).toList();

      // Crear el objeto Calculation
      final calculation = Calculation(
        nombre: result['nombre']!,
        descripcion: result['descripcion']!,
        ingredientes: items,
        total: resultado,
        fechaCreacion: DateTime.now(),
      );

      // Guardar en Firebase
      print('🔥 FIREBASE: Iniciando guardado...');
      
  // PRUEBA DE CONECTIVIDAD PRIMERO
  print('🔥 FIREBASE: Probando conectividad...');
  await _databaseService.testFirebaseWrite();

  if (!mounted) return;

  final calculationId = await _databaseService.createCalculation(calculation);
  print('🔥 FIREBASE: Resultado: $calculationId');

      // Ocultar indicador de carga
  if (!mounted) return;

  ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (calculationId != null) {
        print('🔥 FIREBASE: ✅ Guardado exitoso');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Cálculo "${result['nombre']}" guardado exitosamente!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        print('🔥 FIREBASE: ❌ Error en guardado');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Error al guardar el cálculo. Intenta nuevamente.'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      print('Error al guardar cálculo: $e');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }
}

// Widget de diálogo para editar el cálculo
class _DialogoEditarCalculo extends StatefulWidget {
  final String nombreInicial;
  final String descripcionInicial;

  const _DialogoEditarCalculo({
    Key? key,
    required this.nombreInicial,
    required this.descripcionInicial,
  }) : super(key: key);

  @override
  _DialogoEditarCalculoState createState() => _DialogoEditarCalculoState();
}

class _DialogoEditarCalculoState extends State<_DialogoEditarCalculo> {
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.nombreInicial);
    _descripcionController = TextEditingController(text: widget.descripcionInicial);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.edit, color: Colors.blue[700]),
          const SizedBox(width: 8),
          const Text('Editar Cálculo'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nombreController,
            decoration: const InputDecoration(
              labelText: 'Nombre del cálculo',
              hintText: 'Ej: Compras del mes',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.title),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descripcionController,
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
              hintText: 'Detalles adicionales...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.description),
            ),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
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
            if (_nombreController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Por favor ingresa un nombre para el cálculo'),
                  backgroundColor: Colors.orange,
                ),
              );
              return;
            }

            Navigator.of(context).pop({
              'nombre': _nombreController.text.trim(),
              'descripcion': _descripcionController.text.trim(),
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: const Text('Actualizar'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}

// Widget de diálogo para guardar el cálculo
class _DialogoGuardarCalculo extends StatefulWidget {
  @override
  _DialogoGuardarCalculoState createState() => _DialogoGuardarCalculoState();
}

class _DialogoGuardarCalculoState extends State<_DialogoGuardarCalculo> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Guardar Cálculo'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nombreController,
            decoration: const InputDecoration(
              labelText: 'Nombre del cálculo',
              hintText: 'Ej: Compras del mes',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descripcionController,
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
              hintText: 'Detalles adicionales...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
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
            if (_nombreController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Por favor ingresa un nombre para el cálculo'),
                  backgroundColor: Colors.orange,
                ),
              );
              return;
            }

            Navigator.of(context).pop({
              'nombre': _nombreController.text.trim(),
              'descripcion': _descripcionController.text.trim(),
            });
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}

// Widget para mostrar el historial de cálculos
class HistorialCalculos extends StatefulWidget {
  @override
  _HistorialCalculosState createState() => _HistorialCalculosState();
}

class _HistorialCalculosState extends State<HistorialCalculos> {
  final DatabaseService _databaseService = DatabaseService();

  // Función para formatear precios en pesos chilenos
  String formatearPesos(double precio) {
    return '\$${precio.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Row(
          children: [
            Icon(Icons.history, color: Colors.red[700]),
            const SizedBox(width: 8),
            const Text(
              'Historial de Cálculos',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const Divider(),
        const SizedBox(height: 16),
        
        // Lista de cálculos
        Expanded(
          child: StreamBuilder<List<Calculation>>(
            stream: _databaseService.getCalculations(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, size: 48, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text(
                        'Error al cargar cálculos',
                        style: TextStyle(color: Colors.red[700]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        style: const TextStyle(fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              // Filtrar cálculos para ocultar los de prueba de conexión
              final allCalculations = snapshot.data ?? [];
              final calculations = allCalculations.where((calc) {
                // Ocultar cálculos que contengan palabras relacionadas con pruebas
                final nombre = calc.nombre.toLowerCase();
                final descripcion = calc.descripcion.toLowerCase();
                
                return !nombre.contains('test') && 
                       !nombre.contains('prueba') && 
                       !nombre.contains('conexion') && 
                       !nombre.contains('connection') &&
                       !descripcion.contains('test') && 
                       !descripcion.contains('prueba') && 
                       !descripcion.contains('conexion') && 
                       !descripcion.contains('connection');
              }).toList();

              if (calculations.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calculate_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No hay cálculos guardados',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Usa la calculadora para crear tu primer cálculo',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: calculations.length,
                itemBuilder: (context, index) {
                  final calculation = calculations[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 3,
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.red[100],
                        child: Icon(Icons.calculate, color: Colors.red[700]),
                      ),
                      title: Text(
                        calculation.nombre,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (calculation.descripcion.isNotEmpty)
                            Text(
                              calculation.descripcion,
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.monetization_on, size: 16, color: Colors.green[600]),
                              const SizedBox(width: 4),
                              Text(
                                'Total: ${formatearPesos(calculation.total)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                  fontSize: 16,
                                ),
                              ),
                              const Spacer(),
                              Icon(Icons.shopping_cart, size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(
                                '${calculation.ingredientes.length} ingredientes',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                              const SizedBox(width: 4),
                              Text(
                                'Creado: ${_formatearFecha(calculation.fechaCreacion)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.list_alt, color: Colors.blue[700]),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Detalles de Ingredientes:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    ...calculation.ingredientes.map((item) => Container(
                                      margin: const EdgeInsets.symmetric(vertical: 4),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.grey[200]!),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.nombre,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  '${item.cantidad} ${item.unidad} × ${formatearPesos(item.precio)}',
                                                  style: TextStyle(
                                                    color: Colors.grey[600],
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                if (item.fechaElaboracion != null || item.fechaVencimiento != null)
                                                  const SizedBox(height: 6),
                                                if (item.fechaElaboracion != null || item.fechaVencimiento != null)
                                                  Text(
                                                    '${item.fechaElaboracion != null ? 'Elab: ${_formatearFecha(item.fechaElaboracion!)}' : ''}${(item.fechaElaboracion != null && item.fechaVencimiento != null) ? ' • ' : ''}${item.fechaVencimiento != null ? 'Ven: ${_formatearFecha(item.fechaVencimiento!)}' : ''}',
                                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.green[50],
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              formatearPesos(item.subtotal),
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green[700],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )).toList(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.edit, size: 18),
                                      label: const Text('Editar'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue[50],
                                        foregroundColor: Colors.blue[700],
                                        side: BorderSide(color: Colors.blue[200]!),
                                      ),
                                      onPressed: () => _editarCalculo(calculation),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  void _editarCalculo(Calculation calculation) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _DialogoEditarCalculo(
        nombreInicial: calculation.nombre,
        descripcionInicial: calculation.descripcion,
      ),
    );

    if (result != null) {
      try {
        final calculationActualizado = calculation.copyWith(
          nombre: result['nombre']!,
          descripcion: result['descripcion']!,
          fechaActualizacion: DateTime.now(),
        );

        final success = await _databaseService.updateCalculation(
          calculation.id!,
          calculationActualizado,
        );

        if (!mounted) return;

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Cálculo actualizado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Error al actualizar el cálculo'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Deletion of saved calculations is not available to standard users in this UI.
  // Admin-only deletion can be implemented later behind authentication/roles.
}