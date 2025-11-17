import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/calculation.dart';

class CalculationHistoryScreen extends StatefulWidget {
  final bool asAdmin;
  final String? adminId;

  const CalculationHistoryScreen({Key? key, this.asAdmin = false, this.adminId}) : super(key: key);

  @override
  State<CalculationHistoryScreen> createState() => _CalculationHistoryScreenState();
}

class _CalculationHistoryScreenState extends State<CalculationHistoryScreen> {
  final DatabaseService _db = DatabaseService();

  String _formatPesos(double precio) {
    return '\$${precio.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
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

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EEF3), // soft background similar to your screenshot
      appBar: AppBar(
        title: const Text('Historial de Cálculos'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.history, color: Color(0xFFB91C1C)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black54),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: StreamBuilder<List<Calculation>>(
          stream: widget.asAdmin ? _db.getCalculationsForAdmin(widget.adminId) : _db.getCalculations(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final calcs = snapshot.data ?? [];
            if (calcs.isEmpty) return const Center(child: Text('No hay cálculos guardados'));

            return ListView.builder(
              itemCount: calcs.length,
              itemBuilder: (context, i) {
                final c = calcs[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: Colors.white,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(12),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE7EB), // light pink circle
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.calculate, color: Color(0xFFD0455B)),
                      ),
                      // add action buttons: select, edit, and delete
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            tooltip: 'Editar cálculo',
                            onPressed: () => _editCalculation(c),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Eliminar cálculo',
                            onPressed: () => _deleteCalculation(c),
                          ),
                          IconButton(
                            icon: const Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
                            tooltip: 'Seleccionar cálculo',
                            onPressed: () {
                              Navigator.of(context).pop(c);
                            },
                          ),
                        ],
                      ),
                      title: Text(c.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.monetization_on, size: 16, color: Color(0xFF2E7D32)),
                              const SizedBox(width: 6),
                              Text('Total: ${_formatPesos(c.total)}', style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 12, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text('Creado: ${_formatDateTime(c.fechaCreacion)}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              const Spacer(),
                              const Icon(Icons.shopping_cart, size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text('${c.ingredientes.length} ingredientes', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                      children: c.ingredientes.map((item) {
                        return ListTile(
                          title: Text(item.nombre),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${item.cantidad} ${item.unidad} × ${_formatPesos(item.precio)} = ${_formatPesos(item.subtotal)}'),
                              if (item.fechaElaboracion != null || item.fechaVencimiento != null)
                                const SizedBox(height: 6),
                              if (item.fechaElaboracion != null || item.fechaVencimiento != null)
                                Text(
                                  '${item.fechaElaboracion != null ? 'Elab: ${_formatShortDate(item.fechaElaboracion)}' : ''}${(item.fechaElaboracion != null && item.fechaVencimiento != null) ? ' • ' : ''}${item.fechaVencimiento != null ? 'Ven: ${_formatShortDate(item.fechaVencimiento)}' : ''}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            );
          },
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
                'Página 8',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB91C1C),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editCalculation(Calculation calc) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _EditCalculationDialog(
        nombre: calc.nombre,
        descripcion: calc.descripcion,
      ),
    );

    if (result != null && calc.id != null) {
      try {
        final updatedCalc = calc.copyWith(
          nombre: result['nombre']!,
          descripcion: result['descripcion']!,
          fechaActualizacion: DateTime.now(),
        );

        final success = widget.asAdmin
            ? await _db.updateCalculationForAdmin(calc.id!, updatedCalc, adminId: widget.adminId)
            : await _db.updateCalculation(calc.id!, updatedCalc);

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

  void _deleteCalculation(Calculation calc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Confirmar Eliminación'),
          ],
        ),
        content: Text('¿Estás seguro que deseas eliminar el cálculo "${calc.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && calc.id != null) {
      try {
        final success = widget.asAdmin
            ? await _db.deleteCalculationForAdmin(calc.id!, adminId: widget.adminId)
            : await _db.deleteCalculation(calc.id!);

        if (!mounted) return;

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ "${calc.nombre}" eliminado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Error al eliminar el cálculo'),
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
}

// Dialog widget for editing calculation name and description
class _EditCalculationDialog extends StatefulWidget {
  final String nombre;
  final String descripcion;

  const _EditCalculationDialog({
    Key? key,
    required this.nombre,
    required this.descripcion,
  }) : super(key: key);

  @override
  State<_EditCalculationDialog> createState() => _EditCalculationDialogState();
}

class _EditCalculationDialogState extends State<_EditCalculationDialog> {
  late TextEditingController _nombreController;
  late TextEditingController _descripcionController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.nombre);
    _descripcionController = TextEditingController(text: widget.descripcion);
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.edit, color: Colors.blue),
          SizedBox(width: 8),
          Text('Editar Cálculo'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nombreController,
            decoration: const InputDecoration(
              labelText: 'Nombre del cálculo',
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
                  content: Text('El nombre no puede estar vacío'),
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
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
