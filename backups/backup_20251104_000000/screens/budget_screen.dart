import 'package:flutter/material.dart';
import '../services/database_service.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final DatabaseService _databaseService = DatabaseService();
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
        backgroundColor: const Color.fromARGB(255, 243, 33, 33),
        elevation: 2,
        actions: [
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
                    '\$${ingrediente['precio'].toStringAsFixed(3)} por kg',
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

  const CalculadoraIngredientes({Key? key, required this.ingredientes}) : super(key: key);

  @override
  State<CalculadoraIngredientes> createState() => _CalculadoraIngredientesState();
}

class _CalculadoraIngredientesState extends State<CalculadoraIngredientes> {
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
                                subtitle: Text('${formatearPesos(ingrediente['precio'].toDouble())} / ${obtenerSimboloUnidad(ingrediente['unidad'])}'),
                                trailing: ElevatedButton.icon(
                                  onPressed: () => _mostrarDialogoCantidad(ingrediente),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.add, size: 16),
                                  label: Text('Agregar'),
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
                      'Precio: ${formatearPesos(ingrediente['precio'].toDouble())} por ${obtenerSimboloUnidad(unidad)}',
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
    double precio = ingrediente['precio'].toDouble();
    double total = precio * cantidad;

    setState(() {
      ingredientesSeleccionados.add({
        'nombre': ingrediente['nombre'],
        'precio': precio,
        'cantidad': cantidad,
        'total': total,
        'categoria': ingrediente['categoria'],
        'unidad': unidad,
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

  void _guardarCalculo() {
    if (ingredientesSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay ingredientes para guardar')),
      );
      return;
    }

    // Aquí puedes implementar la lógica para guardar en Firebase
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cálculo guardado: ${formatearPesos(resultado)}'),
        backgroundColor: Colors.green,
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

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }
}
