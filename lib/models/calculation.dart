class CalculationItem {
  final String nombre;
  final double precio;
  final double cantidad; 
  final String unidad;
  final String categoria;
  final double subtotal;
  final DateTime? fechaElaboracion;
  final DateTime? fechaVencimiento;

  CalculationItem({
    required this.nombre,
    required this.precio,
    required this.cantidad,
    required this.unidad,
    required this.categoria,
    required this.subtotal,
    this.fechaElaboracion,
    this.fechaVencimiento,
  });

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'precio': precio,
      'cantidad': cantidad,
      'unidad': unidad,
      'categoria': categoria,
      'subtotal': subtotal,
      'fechaElaboracion': fechaElaboracion?.toIso8601String(),
      'fechaVencimiento': fechaVencimiento?.toIso8601String(),
    };
  }

  factory CalculationItem.fromMap(Map<String, dynamic> map) {
    return CalculationItem(
      nombre: map['nombre'] ?? '',
      precio: (map['precio'] ?? 0).toDouble(),
      cantidad: (map['cantidad'] ?? 0).toDouble(),
      unidad: map['unidad'] ?? '',
      categoria: map['categoria'] ?? '',
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      fechaElaboracion: map['fechaElaboracion'] != null ? DateTime.parse(map['fechaElaboracion']) : null,
      fechaVencimiento: map['fechaVencimiento'] != null ? DateTime.parse(map['fechaVencimiento']) : null,
    );
  }
}

class Calculation {
  final String? id;
  final String nombre;
  final String descripcion;
  final List<CalculationItem> ingredientes;
  final double total;
  final DateTime fechaCreacion;
  final DateTime? fechaActualizacion;

  Calculation({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.ingredientes,
    required this.total,
    required this.fechaCreacion,
    this.fechaActualizacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'ingredientes': ingredientes.map((item) => item.toMap()).toList(),
      'total': total,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion?.toIso8601String(),
    };
  }

  factory Calculation.fromMap(Map<String, dynamic> map) {
    return Calculation(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
      ingredientes: (map['ingredientes'] as List<dynamic>?)
              ?.map((item) => CalculationItem.fromMap(Map<String, dynamic>.from(item)))
              .toList() ??
          [],
      total: (map['total'] ?? 0).toDouble(),
      fechaCreacion: DateTime.parse(map['fechaCreacion']),
      fechaActualizacion: map['fechaActualizacion'] != null
          ? DateTime.parse(map['fechaActualizacion'])
          : null,
    );
  }

  // Método para crear una copia con cambios
  Calculation copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    List<CalculationItem>? ingredientes,
    double? total,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Calculation(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      ingredientes: ingredientes ?? this.ingredientes,
      total: total ?? this.total,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return 'Calculation(id: $id, nombre: $nombre, total: $total, ingredientes: ${ingredientes.length})';
  }
}